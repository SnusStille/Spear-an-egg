-- Build the title menu from server counters and the same catalog as the client.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local TitleConfig = require(Shared:WaitForChild("TitleConfig"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local PlotConfig = require(Shared:WaitForChild("PlotConfig"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local farm = require(Shared:WaitForChild("Farm"))

local AchievementService = {}

local function countOwned(catalog, owned)
	local count, goal = 0, 0
	for _, item in ipairs(catalog) do
		if not item.Placeholder then
			goal += 1
			if owned[item.Id] then
				count += 1
			end
		end
	end
	return count, goal
end

local function progress(data)
	local world = 0
	for order, zone in ipairs(ZoneConfig.Zones) do
		if data.UnlockedWorlds[zone.Id] then
			world = order
		end
	end
	local mastered = 0
	if data.Farm and data.Farm.Harvests then
		for i in farm.Crops do
			if (data.Farm.Harvests[tostring(i)] or 0) >= farm.Need(i) then
				mastered += 1
			end
		end
	end
	local bestGrowth = 0
	for _, pet in pairs(data.Pets or {}) do
		if type(pet) == "table" then
			bestGrowth = math.max(bestGrowth, tonumber(pet.GrowthXP) or 0)
		end
	end
	local found, pets = countOwned(PetConfig.List, data.DiscoveredPets)
	local owned, spears = countOwned(SpearCatalog.List, data.OwnedSpears)
	return {
		groves = (data.Farm and data.Farm.Zone) or 1,
		growth = bestGrowth,
		mastered = mastered,
		throws = data.TotalThrows,
		hatches = data.TotalHatches,
		perfects = data.TotalPerfectThrows,
		giantEggs = data.GiantEggsBroken,
		playtime = math.floor(data.PlaytimeSeconds / 3600),
		world = world,
		machine = data.MachineLevel,
		plot = data.PlotLevel,
		index = found,
		spears = owned,
		vip = if data.OwnedPasses.VIP == true then 1 else 0,
	}, {
		index = pets,
		spears = spears,
		machine = EconomyConfig.Machine.MaxLevel,
		plot = PlotConfig.ReleasedMax(),
	}
end

-- Gifts and admin grants must not count as a first hatch.
function AchievementService.RecordHatch(data, tier)
	for _, def in ipairs(TitleConfig.Achievements) do
		if def.Kind == "firstTier" and def.Arg == tier then
			local entry = data.AchState.a[def.Id] or {}
			entry.p = 1
			data.AchState.a[def.Id] = entry
			break
		end
	end
end

function AchievementService.Sync(player, data, force)
	local state = data.AchState
	local initial = player:GetAttribute("AchState") == nil
	local changed = initial or force
	local values, goals = progress(data)
	local visible, titles, unlocked = {}, {}, {}
	local unread = 0
	for _, def in ipairs(TitleConfig.Achievements) do
		local prior = state.a[def.Id]
		local entry = if type(prior) == "table" then prior else {}
		local goal = goals[def.Kind] or def.Goal
		local value = values[def.Kind]
		if def.Kind == "firstTier" then
			value = tonumber(entry.p) or 0
		elseif def.Kind == "spear" then
			value = if data.OwnedSpears[def.Arg] then 1 else 0
		end

		-- SECURITY: only supported objectives grant titles. Staff roles and future
		-- objectives never become equippable via arbitrary legacy profile entries.
		if value ~= nil and goal and goal > 0 then
			local earned = entry.s == "claimed" or entry.s == "ready"
			if earned and def.Kind ~= "vip" then
				value = goal
			end
			local amount = math.clamp(value, 0, goal)
			local status = if amount == goal then "claimed" else "locked"
			if amount ~= entry.p or goal ~= entry.g or status ~= entry.s then
				changed = true
				entry.p, entry.g, entry.s = amount, goal, status
				if status == "claimed" and not initial and not earned then
					entry.n, entry.t = true, os.time()
					table.insert(unlocked, def.Title)
				elseif status == "locked" then
					entry.n = nil
				end
			end
			if status == "claimed" then
				table.insert(titles, def.Title)
				if entry.n then
					unread += 1
				end
			end
			state.a[def.Id] = entry
			visible[def.Id] = entry
		end
	end

	local eq = state.eq
	if type(eq) ~= "string" or eq == "" then
		eq = data.EquippedTitle
	end
	local old = TitleConfig.Get(eq)
	if old then
		eq = old.Title
	end
	if not table.find(titles, eq) then
		eq = ""
	end
	if eq ~= state.eq or eq ~= data.EquippedTitle then
		changed = true
	end
	state.eq, data.EquippedTitle = eq, eq
	if not changed then
		return
	end
	player:SetAttribute("Title", eq)
	player:SetAttribute("EquippedTitle", eq)
	player:SetAttribute("AchievementsClaimable", unread)
	player:SetAttribute("AchState", HttpService:JSONEncode({ a = visible, t = titles, eq = eq }))
	local remote = Remotes:FindFirstChild("TitleUnlocked")
	if #unlocked > 0 and remote then
		remote:FireClient(player, unlocked)
	end
end

function AchievementService.Handle(player, data, action, arg)
	local state = data.AchState
	if action == "Equip" and type(arg) == "string" then
		local def = TitleConfig.ForTitle(arg)
		local entry = def and state.a[def.Id]
		if not entry or entry.s ~= "claimed" or def.Kind == "role" then
			return { ok = false, reason = "unclaimed" }
		end
		state.eq, data.EquippedTitle = arg, arg
	elseif action == "Unequip" then
		state.eq, data.EquippedTitle = "", ""
	elseif action == "Seen" then
		for _, entry in pairs(state.a) do
			if type(entry) == "table" then
				entry.n = nil
			end
		end
	elseif action == "Look" and (arg == "Throne" or arg == "Classic") then
		data.Settings.TitleLook = arg
		player:SetAttribute("TitleLook", arg)
	elseif (action == "Walk" or action == "Face") and (arg == "On" or arg == "Off") then
		local key = "Title" .. action
		data.Settings[key] = arg == "On"
		player:SetAttribute(key, data.Settings[key])
	elseif action == "State" then
		return { ok = true, state = player:GetAttribute("AchState") }
	else
		return { ok = false, reason = "invalid" }
	end
	AchievementService.Sync(player, data, true)
	return { ok = action ~= "Equip" or state.eq == arg, state = player:GetAttribute("AchState") }
end

return AchievementService
