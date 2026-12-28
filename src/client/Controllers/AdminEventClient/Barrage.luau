local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MapConfig"))

local Barrage = {}
local class = {}
class.__index = class

local function smooth(value: number)
	value = math.clamp(value, 0, 1)
	return value * value * (3 - value * 2)
end

local function cr(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number)
	local function step(dt, vector3, vector3_5)
		return dt + math.max((vector3_5 - vector3).Magnitude, 0.001) ^ 0.5
	end
	local result = step(0, vector3, vector3_2)
	local result2 = step(result, vector3_2, vector3_3)
	local result3 = step(result2, vector3_3, vector3_4)
	local sum = result + (result2 - result) * p
	local sum2 = vector3 * ((result - sum) / (result - 0)) + vector3_2 * ((sum - 0) / (result - 0))
	local sum3 = vector3_2 * ((result2 - sum) / (result2 - result)) + vector3_3 * ((sum - result) / (result2 - result))
	local sum4 = vector3_3 * ((result3 - sum) / (result3 - result2))
		+ vector3_4 * ((sum - result2) / (result3 - result2))
	local sum5 = sum2 * ((result2 - sum) / (result2 - 0)) + sum3 * ((sum - 0) / (result2 - 0))
	local sum6 = sum3 * ((result3 - sum) / (result3 - result)) + sum4 * ((sum - result) / (result3 - result))
	return sum5 * ((result2 - sum) / (result2 - result)) + sum6 * ((sum - result) / (result2 - result))
end

function Barrage.Build(data)
	local self = setmetatable({}, class)
	local start, tip = data.start, data.tip
	local unit = data.dir0.Unit
	local dirEndUnit = data.dirEnd.Unit
	local list = { start, start + unit * 55 }
	local v = MapConfig.ZToDistance(start.Z) + 300
	local zToDistance = MapConfig.ZToDistance(tip.Z)
	local x, x2 = start.X, tip.X
	local laneX = data.laneX or 0
	local cruise = data.cruise or 52
	local v2 = v
	while v2 < zToDistance - 650 do
		local ratio = (v2 - v) / math.max(1, zToDistance - 650 - v)
		local x3
		if ratio < 0.2 then
			x3 = x + (laneX - x) * smooth(ratio / 0.2)
		else
			x3 = laneX + (x2 - laneX) * smooth((ratio - 0.75) / 0.25)
		end
		local z = MapConfig.DistanceToZ(v2)
		table.insert(list, Vector3.new(x3, MapConfig.GroundY(z) + cruise, z))
		v2 += v2 < 1000 and 450 or 900
	end
	table.insert(list, tip - dirEndUnit * 260)
	table.insert(list, tip - dirEndUnit * 90)
	table.insert(list, tip)

	local pos = { start }
	local cum = { 0 }
	for i = 1, #list - 1 do
		local item = list[i - 1] or list[i] * 2 - list[i + 1]
		local item2, item3 = list[i], list[i + 1]
		local item4 = list[i + 2] or list[i + 1] * 2 - list[i]
		local distance = (item3 - item2).Magnitude
		local count = math.clamp(math.floor(distance / 10), 6, 110)
		for j = 1, count do
			local po = cr(item, item2, item3, item4, j / count)
			cum[#cum + 1] = cum[#cum] + (po - pos[#pos]).Magnitude
			pos[#pos + 1] = po
		end
	end
	local entry = cum[#cum]
	self.pos = pos
	self.cum = cum
	self.L = entry
	self.dirEnd = dirEndUnit
	self.tip = tip

	local duration = data.duration
	self.Dur = duration
	local scaledDuration = math.min(1.4, duration * 0.3)
	local scaledDuration2 = math.min(0.95, duration * 0.2)

	local sum = 0
	local prof = { 0 }
	local dt = duration / 240
	local function shape(x)
		local v = smooth(x / scaledDuration) * 0.9 + 0.1
		if x > duration - scaledDuration2 then
			v -= smooth((x - (duration - scaledDuration2)) / scaledDuration2) * 0.5800000000000001
		end
		return v
	end
	for i = 1, 240 do
		local product = (i - 0.5) * dt
		sum += shape(product) * dt

		prof[i + 1] = sum
	end
	for i = 1, 241 do
		prof[i] = prof[i] / sum * self.L
	end
	self.prof = prof
	self.N = 240
	self.dt = dt
	self.vmax = self.L / sum
	return self
end

function class:Dist(p: number)
	if p <= 0 then return 0 end
	if self.Dur <= p then return self.L end
	local ratio = p / self.dt
	local rounded = math.floor(ratio)
	local difference = ratio - rounded
	return self.prof[rounded + 1] + (self.prof[rounded + 2] - self.prof[rounded + 1]) * difference
end

function class:AtDist(p: number)
	local cum = self.cum
	if p <= 0 then return self.pos[1] end
	if self.L <= p then return self.pos[#self.pos] end
	local v, v2 = 1, #cum
	while v2 - v > 1 do
		local v3 = (v + v2) // 2
		if cum[v3] <= p then
			v = v3
		else
			v2 = v3
		end
	end
	local alpha = (p - cum[v]) / math.max(1e-6, cum[v2] - cum[v])
	return self.pos[v]:Lerp(self.pos[v2], alpha)
end

function class:Sample(p: number)
	local dist = self:Dist(p)
	local result = self:AtDist(dist)
	local result2 = self:AtDist(math.max(0, dist - 6))
	local result3 = self:AtDist(math.min(self.L, dist + 6))
	local v = if (result3 - result2).Magnitude > 0.001 then (result3 - result2).Unit else self.dirEnd

	local unit = v:Lerp(self.dirEnd, smooth((dist / self.L - 0.985) / 0.015)).Unit
	local v2 = (self:Dist(p + 0.02) - self:Dist(p - 0.02)) / 0.04
	return result, unit, v2
end

return Barrage