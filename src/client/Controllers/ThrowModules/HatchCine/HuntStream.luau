local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MapConfig = require(Shared:WaitForChild("MapConfig"))
local LocalPlayer = Players.LocalPlayer
local HuntStream = {}

local list = { 0, -1, 1 }
local list2 = { -2, -3, 2 }
local list3 = { 0, -1, -2 }

local list4 = {}
local debounce = false
local duration = 0.4
local flag = false
local list5 = {}

local function put(z: number, p: number, from: number, till: number)
	z = math.round(z) * 200
	if z > -1250 or -z > MapConfig.FieldEndDistance + 300 then return end
	for _, item in ipairs(list4) do
		if math.abs(item.z - z) < 90 then
			item.p = math.min(item.p, p)
			item.from = math.min(item.from, from)
			item.till = math.max(item.till, till)
			return
		end
	end
	local t
	for _, item in ipairs(list5) do
		if item.t and item.z == z and os.clock() - item.t < 4 then t = item.t end
	end
	table.insert(list4, { z = z, p = p, from = from, till = till, t = t })
end

local function worldAt(p: number)
	local success, result = pcall(function()
		local zToDistance = MapConfig.ZToDistance(p)
		for i, v in ipairs(require(script.Parent:WaitForChild("HuntStage")).zones()) do
			if zToDistance >= v.StartDistance and zToDistance < v.EndDistance then return i end
		end
		return nil
	end)
	return if success then result else nil
end
local function neighbour(p: number, p2: number)
	local result = worldAt(p)
	local v = result and require(script.Parent:WaitForChild("HuntStage")).zones()[result + p2]
	return if v then MapConfig.DistanceToZ((v.StartDistance + v.EndDistance) / 2) else nil
end
local function plan(p: number, list6, seconds: number, seconds2: number)
	list5 = list4
	local result = worldAt(p)
	local neighbour2 = neighbour(p, 1)
	local neighbour3 = neighbour(p, -1)
	local neighbour4 = neighbour(p, -2)
	local neighbour5 = neighbour(p, -3)
	p /= 200
	list4 = {}
	local now = os.clock()
	local endTime = now + seconds
	local list7 = {}
	for _, item in ipairs(list6) do
		if item < -1250 then table.insert(list7, item) end
	end
	for i, item in ipairs(list) do
		put(p + item, i, if i == 3 and #list7 >= 3 then endTime else now, now + seconds2)
	end
	if neighbour2 then put(neighbour2 / 200, 3.2, now, now + seconds2) end
	if neighbour3 then put(neighbour3 / 200, 3.4, now, now + seconds2) end
	for i, item in ipairs(list7) do
		local flag = result ~= nil and worldAt(item) == result - 2
		if flag then neighbour4 = nil end
		for j = 1, 2 do
			put(item / 200 + list3[j], 3 + (i - 1) * 2 + j, now, if flag and j == 1 then now + seconds2 else endTime)
		end
	end
	local count = 0
	for _, item in ipairs(list4) do
		if now >= item.from then count += 1 end
	end
	local function rest(z: number?, p: number, p2: number)
		if not z then return end
		local flag = count < 10
		if flag then count += 1 end
		put(z, p, if flag then now else endTime + p2, now + seconds2)
	end
	rest(neighbour4 and neighbour4 / 200, 35, 0.3)
	rest(neighbour5 and neighbour5 / 200, 36, 0.8)
	for i, item in ipairs(list2) do
		rest(p + item, 40 + i, 0.8 + 0.5 * i)
	end
end
local function ask(foundItem)
	foundItem.t = os.clock()
	task.spawn(function()
		pcall(function()
			LocalPlayer:RequestStreamAroundAsync(Vector3.new(0, MapConfig.GroundY(foundItem.z) + 6, foundItem.z), 6)
		end)
	end)
end
local function run()
	if debounce then return end
	debounce = true
	task.spawn(function()
		local lastTime = 0
		while #list4 > 0 do
			local now = os.clock()
			local foundItem, foundItem2
			for i = #list4, 1, -1 do
				local item = list4[i]
				if now > item.till then
					table.remove(list4, i)
				elseif not (now < item.from) then
					if not item.t then
						if not foundItem or item.p < foundItem.p then foundItem = item end
					elseif now - item.t > 2.5 and (not foundItem2 or item.t < foundItem2.t) then
						foundItem2 = item
					end
				end
			end
			if foundItem and now - lastTime >= duration then
				lastTime = now
				ask(foundItem)
			elseif foundItem2 then
				ask(foundItem2)
			end

			task.wait(0.05)
		end
		debounce = false
	end)
end
function HuntStream.Aim()
	if not Workspace.StreamingEnabled or flag then return end
	local success, result = pcall(function()
		local ThrowTargeting = require(Shared:WaitForChild("ThrowTargeting"))
		local ThrowConfig = require(Shared:WaitForChild("ThrowConfig"))
		local debugPower = tonumber(LocalPlayer:GetAttribute("DebugPower"))
			or tonumber(LocalPlayer:GetAttribute("Power"))
			or 0
		return ThrowTargeting.Resolve(
			debugPower,
			ThrowConfig.MeterMax,
			LocalPlayer:GetAttribute("ThrowTarget"),
			LocalPlayer:GetAttribute("ThrowWorld")
		).distance
	end)
	if not success or type(result) ~= "number" or result ~= result then return end
	result = math.clamp(result, 0, MapConfig.FieldEndDistance)
	local foci = {}
	pcall(function()
		local HuntStage = require(script.Parent:WaitForChild("HuntStage"))
		for _, v in ipairs(HuntStage.zones()) do
			if result >= v.StartDistance and result < v.EndDistance then
				foci = HuntStage.plan(v.Order).foci
			end
		end
	end)
	duration = 0.4
	plan(MapConfig.DistanceToZ(result), foci, 25, 25)
	run()
end
function HuntStream.Throw(vector3: Vector3, options)
	if not Workspace.StreamingEnabled then return end
	flag = true
	local list = {}
	for _, option in ipairs(options or {}) do
		table.insert(list, option.cf.Position.Z)
	end
	duration = 0.2
	plan(vector3.Z, list, if #list >= 3 then 11.5 else 9.5, 200)
	run()
end
function HuntStream.Stop()
	flag = false
	table.clear(list4)
end
function HuntStream.Rest()
	if not flag then table.clear(list4) end
end
return HuntStream