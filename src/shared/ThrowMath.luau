local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ThrowConfig = require(ReplicatedStorage.Shared.ThrowConfig)

local ThrowMath = {}

local EconomyConfig = require(script.Parent:WaitForChild("EconomyConfig"))

function ThrowMath.DistanceForPower(p: number)
	return EconomyConfig.DistanceForPower(p)
end

function ThrowMath.FlightTime(x: number): number
	local value = ThrowConfig.FlightTimeBase
		+ ThrowConfig.FlightTimeLog * math.log(1 + math.max(0, x) / ThrowConfig.FlightTimeLogScale)
	return math.clamp(value, ThrowConfig.FlightTimeMin, ThrowConfig.FlightTimeMax)
end

function ThrowMath.MeterPosition(x: number)
	local meterHalfPeriod = ThrowConfig.MeterHalfPeriod
	local ratio = math.max(0, x) % (2 * meterHalfPeriod) / meterHalfPeriod
	local v = if ratio <= 1 then ratio else 2 - ratio
	-- Modulo rounding can produce a tiny negative value at a full period.
	return math.clamp(v, 0, 1) ^ ThrowConfig.MeterCurve
end

local MeterCurve = ThrowConfig.MeterCurve
local v = (1 - 0.5 / ThrowConfig.MeterMax) ^ (1 / MeterCurve)
ThrowMath.PerfectPosition = (1 - (1 - v) * (ThrowConfig.PerfectWindowScale or 1)) ^ MeterCurve

function ThrowMath.ValueAtPosition(meterPosition: number)
	if ThrowMath.PerfectPosition <= meterPosition then return ThrowConfig.MeterMax end
	return math.min(math.floor(meterPosition * ThrowConfig.MeterMax + 0.5), ThrowConfig.MeterMax - 1)
end

function ThrowMath.MeterValue(value: number)
	return ThrowMath.ValueAtPosition(ThrowMath.MeterPosition(value))
end

function ThrowMath.PowerBonus(p: number)
	return ThrowMath.MeterRating(p).Bonus or 0
end

function ThrowMath.BonusText(p: number): string
	return ("+%d%%"):format(math.floor(ThrowMath.PowerBonus(p) * 100 + 0.5))
end

function ThrowMath.EffectivePower(p: number, p2: number)
	return math.max(0, p) * (1 + ThrowMath.PowerBonus(p2))
end

function ThrowMath.DistanceForEffectivePower(x: number)
	return ThrowMath.DistanceForPower(math.max(0, x) / (ThrowConfig.PowerBonusNormalize or 2))
end

function ThrowMath.Multiplier(p: number)
	return 1 + ThrowMath.PowerBonus(p)
end

function ThrowMath.LegacyMultiplier(x: number)
	if ThrowConfig.MeterMax <= x then return ThrowConfig.MaxMultiplier end
	local clamped = math.clamp(x / ThrowConfig.MeterMax, 0, 1)
	local multiplierCurve = ThrowConfig.MultiplierCurve
	local v = multiplierCurve[#multiplierCurve][2]
	for i = 1, #multiplierCurve - 1 do
		local entry, entry2 = multiplierCurve[i], multiplierCurve[i + 1]
		if clamped <= entry2[1] then
			v = entry[2] + (entry2[2] - entry[2]) * (clamped - entry[1]) / (entry2[1] - entry[1])
			break
		end
	end
	return math.floor(v * 10 + 0.5) / 10
end

function ThrowMath.MultiplierText(value: number): string
	if value == math.floor(value) then return ("×%d"):format(value) end
	return ("×%.1f"):format(value)
end

function ThrowMath.StrengthMultiplier(p: number)
	return ThrowMath.Multiplier(p)
end

function ThrowMath.MeterRating(x: number)
	for _, meterRating in ipairs(ThrowConfig.MeterRatings) do
		if x >= meterRating.Min then return meterRating end
	end
	return ThrowConfig.MeterRatings[#ThrowConfig.MeterRatings]
end

function ThrowMath.MeterRange(p: number, p2: number)
	local minMeterValue, maxMeterValue = math.huge, -math.huge
	local v = p
	while v <= p2 do
		local meterValue = ThrowMath.MeterValue(v)
		minMeterValue = math.min(minMeterValue, meterValue)
		maxMeterValue = math.max(maxMeterValue, meterValue)
		v += 0.01
	end
	return minMeterValue, maxMeterValue
end

function ThrowMath.ReturnTime(x: number): number
	return math.min(ThrowConfig.CameraReturnMax, ThrowConfig.CameraReturnTime + x * ThrowConfig.CameraReturnPerStud)
end

function ThrowMath.ApexHeight(x: number)
	local clamped = math.max(0, x)
	return ThrowConfig.ApexBase
		+ (ThrowConfig.ApexMax - ThrowConfig.ApexBase) * (1 - math.exp(-clamped / ThrowConfig.ApexScale))
end

local ZoneConfig = require(script.Parent:WaitForChild("ZoneConfig"))
local MapConfig = require(script.Parent:WaitForChild("MapConfig"))

local function smoothstep(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local function hermite(p: number, p2: number, p3: number, p4: number, p5: number): number
	local product, product2 = p5 * p5, p5 * p5 * p5
	return (product2 * 2 - product * 3 + 1) * p
		+ (product2 - product * 2 + p5) * p2
		+ (product2 * -2 + product * 3) * p3
		+ (product2 - product) * p4
end

local function rawHeight(p: number, apex: number, rise: number, fall: number)
	if rise + fall >= 0.85 then
		local v = if p <= 0.45 then 1 - p / 0.45 else (p - 0.45) / 0.55
		return apex * (1 - v * v)
	end
	if p <= rise then
		local remaining = 1 - p / rise
		return apex * (1 - remaining * remaining)
	end
	local scaledApex = apex * 0.42
	local remaining = 1 - fall
	local difference = remaining - rise
	if remaining >= p then
		return hermite(apex, 0, scaledApex, (scaledApex - apex) * 1.4, (p - rise) / difference)
	end
	return hermite(
		scaledApex,
		(scaledApex - apex) * 1.4 / difference * fall,
		0,
		-scaledApex * 2.6,
		(p - remaining) / fall
	)
end

local function ceilingTable(start: Vector3, ground: Vector3, magnitude: number)
	local list = table.create(1601, 0)
	local sceneryTop = ThrowConfig.SceneryTop or {}
	local zoneAtDistance
	local v = 200
	local ceilingMargin = ThrowConfig.CeilingMargin or 40
	for i = 0, 1600 do
		local lerpedStart = start:Lerp(ground, i / 1600)
		local zToDistance = MapConfig.ZToDistance(lerpedStart.Z)

		if
			not zoneAtDistance
			or zToDistance < zoneAtDistance.StartDistance
			or zToDistance >= zoneAtDistance.EndDistance
		then
			zoneAtDistance = ZoneConfig.GetZoneAtDistance(zToDistance)
			v = zoneAtDistance and sceneryTop[zoneAtDistance.Id] or 200
		end
		list[i + 1] = v + MapConfig.GroundHeight(zToDistance) - lerpedStart.Y - ceilingMargin
	end
	local scaledMagnitude = magnitude / 1600

	local clamped = math.clamp(math.floor(420 / scaledMagnitude), 0, 120)
	local list2 = table.create(1601, 0)
	local indices = table.create(1601, 0)
	local index, count, index2 = 1, 0, 1
	for i = 1, 1601 do
		local clamped2 = math.min(1601, i + clamped)
		while clamped2 >= index2 do
			local item = list[index2]
			while index <= count and item <= list[indices[count]] do
				count -= 1
			end
			count += 1
			indices[count] = index2
			index2 += 1
		end
		local clamped3 = math.max(1, i - clamped)
		while clamped3 > indices[index] do
			index += 1
		end
		list2[i] = list[indices[index]]
	end
	local clamped2 = math.clamp(math.floor(320 / scaledMagnitude), 0, 120)
	local list3 = table.create(1602, 0)
	for i = 1, 1601 do
		list3[i + 1] = list3[i] + list2[i]
	end
	local result = table.create(1601, 0)
	for i = 1, 1601 do
		local clamped3 = math.max(1, i - clamped2)
		local clamped4 = math.min(1601, i + clamped2)
		result[i] = math.max(12, (list3[clamped4 + 1] - list3[clamped3]) / (clamped4 - clamped3 + 1))
	end
	return result
end

local function softMin(a: number, b: number): number
	local min = math.min(a, b)
	return min - math.log(math.exp((min - a) / 14) + math.exp((min - b) / 14)) * 14
end

local function buildHeights(apex: number, rise: number, fall: number, list)
	local heights = table.create(1601, 0)
	for i = 0, 1600 do
		local rawHeight2 = rawHeight(i / 1600, apex, rise, fall)
		heights[i + 1] = if rawHeight2 > 0 then softMin(rawHeight2, list[i + 1]) else rawHeight2
	end
	heights[1], heights[1601] = 0, 0
	if rise + fall < 0.85 then
		local foundIndex = 1
		for i = 2, 1601 do
			if heights[i] > heights[foundIndex] then foundIndex = i end
		end
		for i = foundIndex + 1, 1601 do
			heights[i] = math.min(heights[i], heights[i - 1])
		end
		local clamped = math.max(1, 1601 - foundIndex)
		for i = foundIndex + 1, 1600 do
			heights[i] *= 1 - smoothstep((i - foundIndex) / clamped) * 0.4
		end

		local start = math.max(2, foundIndex - 30)
		local limit = math.min(1600, math.floor((1 - fall) * 1600) + 1 - 10)
		for _ = 1, 3 do
			local clone = table.clone(heights)
			for i = start, limit do
				local start2 = math.max(1, i - 10)
				local limit2 = math.min(1601, i + 10)
				local sum, v = 0, limit2 - start2 + 1
				for j = start2, limit2 do
					sum += clone[j]
				end

				local product = smoothstep((i - start) / 30) * smoothstep((limit - i) / 30)
				heights[i] = clone[i] + (sum / v - clone[i]) * product
			end
		end

		local start2 = math.floor((1 - fall) * 1600) + 1
		if start2 > foundIndex + 2 and start2 <= 1600 then
			local height = heights[start2]
			local v = 1601 - start2
			local product = (heights[start2] - heights[start2 - 1]) * v
			for i = start2, 1601 do
				heights[i] = hermite(height, product, 0, -height * 2.6, (i - start2) / v)
			end
		end
		heights[1601] = 0
	end
	return heights
end

local function sampleHeight(heights, value: number)
	local v = math.clamp(value, 0, 1) * 1600
	local clamped = math.clamp(math.floor(v), 0, 1599)
	local difference = v - clamped
	local height, height2 = heights[clamped + 1], heights[clamped + 2]

	local v2 = if clamped == 0 then heights[1] * 2 - heights[2] else heights[clamped]
	local v3 = if clamped + 2 > 1600 then heights[1601] * 2 - heights[1600] else heights[clamped + 3]
	local v4, v5 = (height2 - v2) * 0.5, (v3 - height) * 0.5
	local hermite2 = hermite(height, v4, height2, v5, difference)
	local product = difference * difference
	local sum = (product * 6 - difference * 6) * height
		+ (product * 3 - difference * 4 + 1) * v4
		+ (product * -6 + difference * 6) * height2
		+ (product * 3 - difference * 2) * v5
	return hermite2, sum * 1600
end

local function buildWarp(p: number, p2: number)
	local list = table.create(241, 0)
	local v, v2, remaining = 0.75 / p2, 2.35 / p2, 1 - 1 / p2
	local flag = v2 < remaining
	local v3 = p2 * 58
	if flag then
		local sum, sum2, sum3 = 0, 0, 0
		for i = 0, 240 do
			local fraction = i / 240
			local smoothstep2 = smoothstep((fraction - v) / (v2 - v))
			local smoothstep3 = smoothstep((fraction - remaining) / (1 - remaining))
			local v4 = ((i == 0 or i == 240) and 0.5 or 1) / 240
			sum += v4 * (1 - smoothstep2) * (1 - smoothstep3)
			sum2 += v4 * smoothstep2 * (1 - smoothstep3)
			sum3 += v4 * smoothstep3
		end
		local v4 = p2 * 210
		local ratio = (p - v3 * sum - v4 * sum3) / sum2
		if v4 > ratio * 0.55 then
			ratio = (p - v3 * sum) / (sum2 + sum3 * 0.55)
			v4 = ratio * 0.55
		end
		flag = ratio > v3 * 1.6
		if flag then
			for i = 0, 240 do
				local fraction = i / 240
				local smoothstep2 = smoothstep((fraction - v) / (v2 - v))
				local smoothstep3 = smoothstep((fraction - remaining) / (1 - remaining))
				list[i + 1] = (v3 + (ratio - v3) * smoothstep2) * (1 - smoothstep3) + v4 * smoothstep3
			end
		end
	end
	if not flag then
		for i = 0, 240 do
			list[i + 1] = 1 - smoothstep((i / 240 - 0.55) / 0.45) * 0.45
		end
	end
	local result = table.create(241, 0)
	local sum = 0
	for i = 2, 241 do
		sum += (list[i - 1] + list[i]) * 0.5 / 240
		result[i] = sum
	end
	local result2 = table.create(241, 0)
	local maxValue = 0
	for i = 1, 241 do
		result[i] /= sum
		result2[i] = list[i] / sum
		maxValue = math.max(maxValue, result2[i])
	end
	result[241] = 1
	return result, result2, maxValue * p / p2
end

local function sampleTable(list, value: number)
	local v = math.clamp(value, 0, 1) * 240
	local rounded = math.floor(v)
	if rounded >= 240 then return list[241] end
	return list[rounded + 1] + (list[rounded + 2] - list[rounded + 1]) * (v - rounded)
end

local v2

function ThrowMath.Build(start: Vector3, ground: Vector3, apex: number, duration: number, p: number)
	local magnitude = math.max(Vector3.new(ground.X - start.X, 0, ground.Z - start.Z).Magnitude, 1)
	local rise = math.clamp(apex * 1.7 / magnitude, 0.01, 0.6)
	local fall = math.clamp(math.max(apex * 0.42 * 1.6, 170) / magnitude, 0.01, 0.4)
	local finish = ground
	local v = v2
	local heights

	if v and v.start == start and v.ground == ground and v.apex == apex then
		heights = table.clone(v.heights)
	else
		heights = buildHeights(apex, rise, fall, ceilingTable(start, ground, magnitude))
		v2 = { start = start, ground = ground, apex = apex, heights = table.clone(heights) }
	end
	for _ = 1, 3 do
		local _, y = sampleHeight(heights, 1)
		local unit = (finish - start + Vector3.new(0, y, 0)).Unit
		finish = ground - unit * (p - ThrowConfig.EmbedDepth)
	end
	local warp, rate, maxSpeed = buildWarp(magnitude, math.max(duration, 0.1))
	local peak = 0
	for _, height in ipairs(heights) do
		peak = math.max(peak, height)
	end
	return {
		Start = start, Finish = finish, Ground = ground, Apex = apex, Duration = duration,
		Rise = rise, Fall = fall, Warp = warp, Rate = rate, MaxSpeed = maxSpeed,
		Heights = heights, Peak = peak,
	}
end

function ThrowMath.Progress(data, p: number)
	local value = p / data.Duration
	return sampleTable(data.Warp, value), sampleTable(data.Rate, value) / data.Duration
end

local function pathPoint(data, alpha: number)
	local y, y2 = sampleHeight(data.Heights, alpha)
	local sum = data.Start:Lerp(data.Finish, alpha) + Vector3.new(0, y, 0)
	return sum, data.Finish - data.Start + Vector3.new(0, y2, 0)
end

function ThrowMath.Position(data, p: number)
	return (pathPoint(data, ThrowMath.Progress(data, p)))
end

function ThrowMath.Velocity(data, velocity: number)
	local alpha, v = ThrowMath.Progress(data, velocity)
	local _, v3 = pathPoint(data, alpha)
	return v3 * v
end

function ThrowMath.CFrameAt(data, duration: number): CFrame
	local alpha = ThrowMath.Progress(data, duration)
	local position, v = pathPoint(data, alpha)

	return CFrame.lookAt(position, position + v, Vector3.yAxis)
end

function ThrowMath.FinalCFrame(data)
	return ThrowMath.CFrameAt(data, data.Duration)
end

function ThrowMath.HeightAt(p, value: number)
	return (sampleHeight(p.Heights, value))
end

local list = {
	{ 0, 1 }, { 150, 1.4 }, { 350, 2.2 }, { 600, 3.5 }, { 925, 6.5 }, { 1325, 12 }, { 1800, 30 }, { 2350, 90 },
	{ 2950, 400 }, { 3600, 2000 }, { 4325, 15000 }, { 5100, 300_000 }, { 5925, 8_000_000 }, { 6800, 2_000_000_000 },
	{ 7725, 1_000_000_000_000 },
	{ 8375, 999_000_000_000_000 },
}

ThrowMath.LuckRampStart = 1
ThrowMath.LuckRampEnd = 1.5
function ThrowMath.LuckForDistance(value: number)
	local luckRampStart = ThrowMath.LuckRampStart
	local luckRampEnd = ThrowMath.LuckRampEnd
	local v = if type(value) == "number" and value == value then math.max(0, value) else 0
	local zones = ZoneConfig.Zones
	local zone = zones[#zones]
	for _, zone2 in ipairs(zones) do
		if v < zone2.EndDistance then
			zone = zone2
			break
		end
	end

	local startDistance, endDistance = zone.StartDistance, zone.EndDistance
	local clamped
	if startDistance < endDistance then
		clamped = math.clamp((v - startDistance) / (endDistance - startDistance), 0, 1)
	else
		clamped = 0
	end
	local product = luckRampStart * (luckRampEnd / luckRampStart) ^ clamped
	if product ~= product or product == math.huge then return luckRampStart end
	return product
end

function ThrowMath.LegacyLuckForDistance(x: number)
	local clamped = math.max(0, x)
	local item = list[#list]
	if clamped >= item[1] then return item[2] end
	for i = 1, #list - 1 do
		local item2, item3 = list[i], list[i + 1]
		if clamped <= item3[1] then
			local ratio = (clamped - item2[1]) / (item3[1] - item2[1])
			return math.exp(math.log(item2[2]) + (math.log(item3[2]) - math.log(item2[2])) * ratio)
		end
	end
	return 1
end

local list2 = { "", "K", "M", "B", "T", "Qd", "Qn" }
function ThrowMath.LuckText(x: number)
	local clamped = math.max(1, x)
	if clamped < 100 then return ("%.1fx"):format(math.floor(clamped * 10) / 10) end
	local count = 0
	while count < #list2 - 1 and clamped >= 1000 ^ (count + 1) * 0.9999999 do
		count += 1
	end
	local ratio = clamped / 1000 ^ count

	local text
	if count == 0 then
		text = tostring(math.floor(ratio))
	elseif ratio < 10 then
		text = ("%.2f"):format(math.floor(ratio * 100 + 1e-6) / 100)
	elseif ratio < 100 then
		text = ("%.1f"):format(math.floor(ratio * 10 + 1e-6) / 10)
	else
		text = tostring(math.floor(ratio + 1e-6))
	end

	if text:find("%.") then text = text:gsub("0+$", ""):gsub("%.$", "") end
	return text .. list2[count + 1] .. "x"
end

function ThrowMath.LuckTier(x: number): number
	return math.clamp(math.log(math.max(1, x)) / 34.5377758945771, 0, 1)
end

local FlightTime = ThrowMath.FlightTime
local entries = {}
function ThrowMath.FlightTime(p: number)
	local entry = FlightTime(p)
	local flightMaxSpeed = ThrowConfig.FlightMaxSpeed
	if type(flightMaxSpeed) ~= "number" or p <= 0 then return entry end
	local index = math.floor(p + 0.5)
	local entry2 = entries[index]
	if entry2 then return entry2 end
	local function peak(p2: number)
		local _, _, v = buildWarp(math.max(p, 1), p2)
		return v
	end

	if peak(entry) > flightMaxSpeed then
		local currentEntry = entry
		local v = math.max(entry * 3, 12)
		for _ = 1, 16 do
			local midpoint = (currentEntry + v) * 0.5
			if peak(midpoint) > flightMaxSpeed then
				currentEntry = midpoint
			else
				v = midpoint
			end
		end
		entry = math.min(v, ThrowConfig.FlightTimeHardMax or 11.5)
	end
	if #entries < 0 then entries = {} end
	entries[index] = entry
	return entry
end

return ThrowMath