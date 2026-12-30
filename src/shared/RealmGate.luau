local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local ZoneConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ZoneConfig"))
local Zones = ZoneConfig.Zones
local RealmGate = {}
RealmGate.Total = #Zones
local function set()
	local unlockedWorlds = LocalPlayer:GetAttribute("UnlockedWorlds")
	if type(unlockedWorlds) ~= "string" then return nil end
	local result = { [Zones[1].Id] = true }
	for match in unlockedWorlds:gmatch("[^,]+") do
		result[match] = true
	end
	return result
end
function RealmGate.Loaded(): boolean
	return set() ~= nil
end
function RealmGate.Count()
	local result = set()
	local count = 0
	for _, zone in ipairs(Zones) do
		if result and result[zone.Id] then count += 1 end
	end
	return count
end
function RealmGate.Has(key): boolean
	local result = set()
	return result ~= nil and Zones[key] ~= nil and result[Zones[key].Id] == true
end
function RealmGate.Mine(): boolean
	return RealmGate.Total > 0 and RealmGate.Count() == RealmGate.Total
end
-- Cosmetic only. The server independently uses OwnerAuth and the loaded profile.
function RealmGate.Tester(): boolean
	local role = LocalPlayer:GetAttribute("StilleRole")
	return role == "Owner" or role == "Admin" or game:GetService("RunService"):IsStudio()
end
function RealmGate.Next()
	local result = set()
	if result then
		for _, zone in ipairs(Zones) do
			if not result[zone.Id] then return zone.DisplayName, zone.Id end
		end
	end
	return nil
end
function RealmGate.State()
	return ReplicatedStorage:GetAttribute("Realm2State") or "sealed"
end
function RealmGate.Open(): boolean
	return ReplicatedStorage:GetAttribute("Realm2Open") == true
end
function RealmGate.CanEnter()
	return RealmGate.Open() and (RealmGate.Mine() or RealmGate.Tester())
end
local lastTime = -10
function RealmGate.Say()
	if os.clock() - lastTime < 3.5 or not RealmGate.Loaded() then return end
	lastTime = os.clock()
	local state = RealmGate.State()
	local count = RealmGate.Count()
	local text, text2

	if RealmGate.Mine() or RealmGate.Tester() then
		if state == "paused" then
			text = "BACK IN A MOMENT"
			text2 = "Realm II is taking a short break."
		elseif state == "open" then
			text = "REALM II PREVIEW"
			text2 = "Walk in!"
		else
			text = "YOU ARE READY!"
			text2 = "All 16 worlds. Realm II opens soon!"
		end
	else
		text = ("%d / %d WORLDS"):format(count, RealmGate.Total)
		text2 = state == "open" and "Unlock all 16 worlds to enter Realm II!"
			or "Unlock all 16 worlds to get in when it opens!"
	end
	pcall(function()
		require(ReplicatedStorage.Shared:WaitForChild("NoticeBanner")).Show(
			text,
			text2,
			RealmGate.Mine() and "ok" or "info",
			4
		)
	end)
end
return RealmGate