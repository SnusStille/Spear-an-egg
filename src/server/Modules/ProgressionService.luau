local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local DailyRewardConfig = require(Shared:WaitForChild("DailyRewardConfig"))
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local OfflineIncomeConfig = require(Shared:WaitForChild("OfflineIncomeConfig"))
local QuestConfig = require(Shared:WaitForChild("QuestConfig"))
local HunterGuildConfig = require(Shared:WaitForChild("HunterGuildConfig"))
local CommunityChestConfig = require(Shared:WaitForChild("CommunityChestConfig"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local TitleConfig = require(Shared:WaitForChild("TitleConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local PlotConfig = require(Shared:WaitForChild("PlotConfig"))

local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local DataService = require(script.Parent:WaitForChild("DataService"))
local ThrowService = require(script.Parent:WaitForChild("ThrowService"))
local TrainingService = require(script.Parent:WaitForChild("TrainingService"))

local ProgressionService = {}

local function utcDay()
	return math.floor(os.time() / 86400)
end

local function nextUtcReset()
	return (utcDay() + 1) * 86400
end

local function ensureQuests(data)
	local day = utcDay()
	if not data.Quests or data.Quests.day ~= day then
		data.Quests = {
			day = day,
			bonusClaimed = false,
			items = {
				{ id = "Hatch", slot = 1, tier = "EASY", icon = "Paw", need = 3, progress = 0, claimed = false, reward = { { Kind = "Money", Minutes = 20, Amount = 5000 } } },
				{ id = "HatchRare", slot = 2, tier = "MEDIUM", icon = "Paw", need = 3, progress = 0, claimed = false, reward = { { Kind = "Money", Minutes = 30, Amount = 10000 }, { Kind = "Boost", Boost = "Luck", Minutes = 10 } } },
				{ id = "Throw", slot = 3, tier = "HARD", icon = "Spear", need = 25, progress = 0, claimed = false, reward = { { Kind = "Money", Minutes = 45, Amount = 25000 }, { Kind = "VoidCharge", Count = 1 } } },
			},
		}
	end
	return data.Quests
end

local function questPayload(player, data)
	local q = ensureQuests(data)
	local list = {}
	local allClaimed = true
	local claimable = 0
	for _, item in ipairs(q.items) do
		if not item.claimed then
			allClaimed = false
			if item.progress >= item.need then
				claimable += 1
			end
		end
		table.insert(list, {
			id = item.id,
			slot = item.slot,
			tier = item.tier,
			icon = item.icon,
			need = item.need,
			progress = item.progress,
			claimed = item.claimed,
			text = QuestConfig.Describe(item.id, item.need),
			reward = item.reward,
		})
	end
	if allClaimed and not q.bonusClaimed then
		claimable += 1
	end
	player:SetAttribute("QuestsClaimable", claimable)
	return {
		ok = true,
		on = true,
		rewardsOn = true,
		day = q.day,
		resetAt = nextUtcReset(),
		quests = list,
		bonus = {
			claimed = q.bonusClaimed == true,
			ready = allClaimed and not q.bonusClaimed,
			reward = {
				{ Amount = 50000, Kind = "Money", Minutes = 60 },
				{ Boost = "Power", Kind = "Boost", Minutes = 15 },
			},
		},
	}
end

local function freshGuildContracts()
	return {
		{ d = "Easy", k = "Throws", n = 15, p = 0, r = 10, s = 1, text = "Complete 15 throws", claimed = false },
		{ d = "Medium", k = "World", n = 80, p = 0, r = 20, s = 2, text = "Hatch 80 creatures in Meadow", claimed = false },
		{ d = "Hard", k = "Size", n = 20, p = 0, r = 40, s = 3, text = "Hatch 20 Giant+ creatures", claimed = false },
		{ d = "Challenge", k = "Giant", n = 6, p = 0, r = 80, s = 4, text = "Help break 6 giant eggs", claimed = false },
	}
end

local function ensureGuild(data)
	local day = utcDay()
	if not data.HunterGuild or data.HunterGuild.day ~= day then
		data.HunterGuild = {
			day = day,
			rr = HunterGuildConfig.Replace.PerDay or 3,
			contracts = freshGuildContracts(),
		}
	end
	return data.HunterGuild
end

local function guildPayload(player, data)
	local g = ensureGuild(data)
	local spears = {}
	for _, sp in ipairs(HunterGuildConfig.Current()) do
		table.insert(spears, {
			key = sp.Key,
			name = sp.Name,
			price = sp.Price,
			available = true,
			owned = data.OwnedSpears[sp.SpearId] == true,
		})
	end
	local claimable = 0
	for _, c in ipairs(g.contracts) do
		if not c.claimed and c.p >= c.n then
			claimable += 1
		end
	end
	player:SetAttribute("HunterGuildClaimable", claimable)
	return {
		ok = true,
		now = os.time(),
		rr = g.rr,
		rrMax = HunterGuildConfig.Replace.PerDay or 3,
		rrNext = nextUtcReset(),
		tokens = data.HunterTokens or 0,
		contracts = g.contracts,
		spears = spears,
	}
end

local function pushUpdates(player)
	local data = DataService.Get(player)
	if not data then return end
	local qu = Remotes:FindFirstChild("QuestUpdate")
	if qu and qu:IsA("RemoteEvent") then
		qu:FireClient(player, questPayload(player, data))
	end
	local hu = Remotes:FindFirstChild("HunterGuildUpdate")
	if hu and hu:IsA("RemoteEvent") then
		hu:FireClient(player, guildPayload(player, data), nil)
	end
end

-- Canonical achievement maintenance. The client keys progress entries by
-- achievement Id (`a[Id] = {p, g, s, n, t}`), keeps claimed Title keys in
-- the `t` list, and reads `eq` as a Title key. Progress for most kinds is
-- derived from counters already stored on the profile, so older saves and
-- achievements that TrackProgress never bumped still advance correctly.
local ACH_SKIP_KINDS = {
	mutIndex = true,
	r2hatch = true,
	seals = true,
	r2machine = true,
	r2index = true,
	story = true,
	eclipse = true,
	eclipseSig = true,
	overlord = true,
}

local function achGoal(ach)
	if ach.Kind == "index" then return ach.Goal or PetConfig.Count or 96 end
	if ach.Kind == "machine" then return ach.Goal or EconomyConfig.Machine.MaxLevel or 18 end
	if ach.Kind == "plot" then return ach.Goal or PlotConfig.MaxLevel() end
	if ach.Kind == "spears" then
		local n = 0
		for _, sp in ipairs(SpearCatalog.List or {}) do
			if not sp.Limited and not sp.Exclusive and not sp.TokenPrice then
				n += 1
			end
		end
		return ach.Goal or n
	end
	return ach.Goal or 1
end

local function achProgress(player, data, ach)
	local kind = ach.Kind
	if kind == "throws" then
		return data.TotalThrows or 0
	elseif kind == "hatches" then
		return data.TotalHatches or 0
	elseif kind == "giantEggs" then
		return data.GiantEggsBroken or 0
	elseif kind == "playtime" then
		return math.floor((data.PlaytimeSeconds or 0) / 3600)
	elseif kind == "machine" then
		return data.MachineLevel or 0
	elseif kind == "plot" then
		return data.PlotLevel or 1
	elseif kind == "world" then
		local best = 0
		for _, zone in ipairs(ZoneConfig.Zones) do
			if data.UnlockedWorlds and data.UnlockedWorlds[zone.Id] then
				best = math.max(best, zone.Order or 0)
			end
		end
		return best
	elseif kind == "firstTier" then
		for petId in pairs(data.DiscoveredPets or {}) do
			if PetConfig.TierOf(petId) == ach.Arg then return 1 end
		end
		for _, pet in pairs(data.Pets or {}) do
			if pet.PetId and PetConfig.TierOf(pet.PetId) == ach.Arg then return 1 end
		end
		return 0
	elseif kind == "index" then
		local n = 0
		for petId in pairs(data.DiscoveredPets or {}) do
			local cfg = PetConfig.Get(petId)
			if cfg and PetConfig.IsReal(cfg) and cfg.WorldId ~= "Rift" then
				n += 1
			end
		end
		return n
	elseif kind == "spear" then
		return if data.OwnedSpears and data.OwnedSpears[ach.Arg] then 1 else 0
	elseif kind == "spears" then
		local n = 0
		for _, sp in ipairs(SpearCatalog.List or {}) do
			if
				not sp.Limited
				and not sp.Exclusive
				and not sp.TokenPrice
				and data.OwnedSpears
				and data.OwnedSpears[sp.Id]
			then
				n += 1
			end
		end
		return n
	elseif kind == "vip" then
		return if data.OwnedPasses and data.OwnedPasses.VIP then 1 else 0
	elseif kind == "role" then
		if ach.Arg == "OWNER" then return if OwnerAuth.IsOwner(player) then 1 else 0 end
		if ach.Arg == "Admin" then return if OwnerAuth.IsAdmin(player) then 1 else 0 end
		return nil
	end
	return nil
end

local function ensureAchievements(player, data)
	if not data then return false end
	if type(data.AchState) ~= "table" then
		data.AchState = { a = {}, t = {}, eq = "", seen = true }
	end
	local st = data.AchState
	if type(st.a) ~= "table" then st.a = {} end
	if type(st.t) ~= "table" then st.t = {} end
	if type(st.eq) ~= "string" then st.eq = "" end
	if st.eq == "" and type(data.EquippedTitle) == "string" and data.EquippedTitle ~= "" then
		st.eq = data.EquippedTitle
	end
	local changed = false
	local owned = {}
	for _, ach in ipairs(TitleConfig.Achievements) do
		local hidden = ach.HideUntilAvailable and ach.Id ~= "FirstCosmic" and ach.Id ~= "VIP"
		if not ACH_SKIP_KINDS[ach.Kind] and not hidden then
			local goal = achGoal(ach)
			local entry = st.a[ach.Id]
			if type(entry) ~= "table" then
				entry = { p = 0, s = "locked", g = goal }
				st.a[ach.Id] = entry
				changed = true
			end
			if goal and goal > 0 and entry.g ~= goal then
				entry.g = goal
				changed = true
			end
			local computed = achProgress(player, data, ach)
			if computed ~= nil then
				computed = math.max(0, math.floor(computed))
				if computed > (entry.p or 0) then
					entry.p = computed
					changed = true
				end
			end
			if entry.s ~= "claimed" and entry.g and entry.g > 0 and (entry.p or 0) >= entry.g then
				entry.s = "claimed"
				entry.n = true
				entry.t = os.time()
				changed = true
			end
			if entry.s == "claimed" then
				owned[ach.Title] = true
				if not entry.t then entry.t = os.time() end
			end
		end
	end
	local titles = {}
	for _, ach in ipairs(TitleConfig.Achievements) do
		if owned[ach.Title] then
			table.insert(titles, ach.Title)
		end
	end
	if #titles ~= #st.t then
		changed = true
	else
		for i, v in ipairs(titles) do
			if st.t[i] ~= v then
				changed = true
				break
			end
		end
	end
	st.t = titles
	local claimable = 0
	for _, entry in pairs(st.a) do
		if type(entry) == "table" and entry.n == true and entry.s == "claimed" then
			claimable += 1
		end
	end
	player:SetAttribute("AchievementsClaimable", claimable)
	return changed
end

-- Offline cash: derived once from the saved LastLeaveAt timestamp and the
-- profile's current money-per-second, then kept as a pending reward on the
-- profile until claimed. The client gates its GUI on the OfflinePending
-- attribute (the pending id) and on away >= 3600s.
local OFFLINE_MIN_SECONDS = 3600
local function refreshOfflinePending(player, data)
	if not data then return nil end
	local pending = data.OfflinePending
	if type(pending) == "table" and type(pending.id) == "string" and (tonumber(pending.amount) or 0) > 0 then
		player:SetAttribute("OfflinePending", pending.id)
		return pending
	end
	local lastLeaveAt = tonumber(data.LastLeaveAt) or 0
	if lastLeaveAt <= 0 then
		player:SetAttribute("OfflinePending", nil)
		return nil
	end
	local away = os.time() - lastLeaveAt
	if away < OFFLINE_MIN_SECONDS then
		player:SetAttribute("OfflinePending", nil)
		return nil
	end
	local amount, eligible = OfflineIncomeConfig.Reward(DataService.ComputeMoneyPerSecond(player), away)
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 then
		player:SetAttribute("OfflinePending", nil)
		return nil
	end
	pending = {
		id = HttpService:GenerateGUID(false),
		amount = amount,
		away = away,
		eligible = eligible,
		credit = false,
		doubleReady = false,
	}
	data.OfflinePending = pending
	player:SetAttribute("OfflinePending", pending.id)
	return pending
end

function ProgressionService.TrackProgress(player, kind, extra)
	local data = DataService.Get(player)
	if not data then return end
	local q = ensureQuests(data)
	local g = ensureGuild(data)
	local changed = false
	for _, item in ipairs(q.items) do
		if not item.claimed then
			if kind == "throw" and item.id == "Throw" then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			elseif kind == "hatch" and item.id == "Hatch" then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			elseif kind == "hatch" and item.id == "HatchRare" and extra and extra.rarity ~= "Common" then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			end
		end
	end
	for _, c in ipairs(g.contracts) do
		if not c.claimed then
			if kind == "throw" and c.k == "Throws" then
				c.p = math.min(c.n, c.p + 1)
				changed = true
			elseif kind == "hatch" and c.k == "World" and extra and extra.worldId == "Meadow" then
				c.p = math.min(c.n, c.p + 1)
				changed = true
			elseif kind == "hatch" and c.k == "Size" and extra and (extra.size == "Giant" or extra.size == "Colossal" or extra.size == "Titan") then
				c.p = math.min(c.n, c.p + 1)
				changed = true
			elseif kind == "giant" and c.k == "Giant" then
				c.p = math.min(c.n, c.p + 1)
				changed = true
			end
		end
	end
	if ensureAchievements(player, data) then
		changed = true
	end
	if data.AchState and data.AchState.a then
		local a = data.AchState.a
		local function bump(key, amount)
			local entry = a[key]
			if entry and entry.g and entry.g > 0 then
				entry.p = math.min(entry.g, (entry.p or 0) + amount)
				if entry.p >= entry.g and entry.s ~= "claimed" then
					entry.s = "claimed"
					entry.n = true
					entry.t = os.time()
					changed = true
				end
			end
		end
		if kind == "throw" then
			-- Throws/hatches are recomputed from profile totals in
			-- ensureAchievements; perfects are the one counter that only
			-- exists in the achievement entries themselves.
			if extra and extra.perfect == true and extra.void ~= true then
				bump("Perfect25", 1)
				bump("Perfect250", 1)
			end
		elseif kind == "hatch" then
			if extra and extra.rarity == "Mythic" then bump("FirstMythic", 1) end
			if extra and extra.rarity == "Secret" then bump("FirstSecret", 1) end
			if extra and extra.rarity == "Divine" then bump("FirstDivine", 1) end
			if extra and extra.rarity == "Cosmic" then bump("FirstCosmic", 1) end
		elseif kind == "giant" then
			-- GiantEggsBroken is recomputed in ensureAchievements.
		end
		if ensureAchievements(player, data) then
			changed = true
		end
	end
	if changed then
		DataService.SyncAttributes(player)
		pushUpdates(player)
	end
end

function ProgressionService.PushInitial(player)
	local data = DataService.Get(player)
	if data then
		local achChanged = ensureAchievements(player, data)
		local before = data.OfflinePending
		refreshOfflinePending(player, data)
		if achChanged or data.OfflinePending ~= before then
			DataService.SyncAttributes(player)
		end
	end
	pushUpdates(player)
end

function ProgressionService.Init()
	table.insert(ThrowService.OnThrowComplete, function(player, payload)
		ProgressionService.TrackProgress(player, "throw", {
			perfect = type(payload) == "table" and payload.Perfect == true,
			void = type(payload) == "table" and payload.SpearId == "Void_Spear",
		})
	end)
	table.insert(ThrowService.OnHatchComplete, function(player, opt)
		ProgressionService.TrackProgress(player, "hatch", {
			rarity = opt.Tier or opt.Rarity,
			worldId = opt.WorldId,
			size = opt.Mutation and opt.Mutation.Size or "Normal",
		})
	end)

	local dailyRemote = Remotes:FindFirstChild("DailyReward")
	if dailyRemote and dailyRemote:IsA("RemoteFunction") then
		dailyRemote.OnServerInvoke = function(player, action, dayArg)
			local data = DataService.Get(player)
			if not data then return { ok = false, msg = "Loading..." } end
			if action == "State" then
				return {
					ok = true,
					claimed = data.DailyClaimed,
					nextAt = data.DailyNextAt,
					claimable = data.DailyClaimed < DailyRewardConfig.LastDay() and os.time() >= (data.DailyNextAt or 0),
				}
			elseif action == "AutoSeen" then
				data.DailyAutoSeen = tonumber(dayArg) or data.DailyClaimed
				player:SetAttribute("DailyAutoSeen", data.DailyAutoSeen)
				return { ok = true }
			elseif action == "Claim" then
				local nextDay = data.DailyClaimed + 1
				if os.time() < (data.DailyNextAt or 0) then
					return { ok = false, msg = "Come back tomorrow!" }
				end
				if nextDay > DailyRewardConfig.LastDay() then
					return { ok = false, msg = "All claimed!" }
				end
				local tpl = DailyRewardConfig.Get(nextDay)
				if not tpl then return { ok = false, msg = "Invalid day" } end
				local mps = DataService.ComputeMoneyPerSecond(player)
				local items = tpl.Items or {}
				for _, item in ipairs(items) do
					if item.Kind == "Money" then
						local amt = DailyRewardConfig.MoneyFor(item.Minutes or 15, mps, data.Level)
						DataService.AddMoney(player, amt)
					elseif item.Kind == "Boost" then
						DataService.AddBoost(player, item.Boost, (item.Minutes or 15) * 60)
					elseif item.Kind == "VoidCharge" then
						data.LuckCharges = (data.LuckCharges or 0) + (item.Count or 1)
					elseif item.Kind == "Spear" then
						DataService.GrantSpear(player, item.SpearId)
					end
				end
				data.DailyClaimed = nextDay
				data.DailyNextAt = os.time() + DailyRewardConfig.Cooldown
				DataService.SyncAttributes(player)
				return { ok = true, day = nextDay, items = items }
			end
			return { ok = false }
		end
	end

	local luckySpin = Remotes:FindFirstChild("LuckySpin")
	if luckySpin and luckySpin:IsA("RemoteFunction") then
		luckySpin.OnServerInvoke = function(player, action, arg)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local function state()
				return {
					Tickets = data.SpinTickets or 0,
					FreeAt = data.SpinFreeAt or 0,
					Now = os.time(),
					Enabled = LuckySpinConfig.SpinsEnabled(),
				}
			end
			if action == "State" then
				return state()
			elseif action == "Buy" then
				if DataService.IsStudio then
					for _, prod in ipairs(LuckySpinConfig.Products or {}) do
						if prod.Key == arg then
							data.SpinTickets = (data.SpinTickets or 0) + (prod.Spins or 1)
							DataService.SyncAttributes(player)
							return { ok = true, State = state() }
						end
					end
				end
				return { ok = false, reason = "Unavailable" }
			elseif action == "Spin" then
				local usedFree = false
				if os.time() >= (data.SpinFreeAt or 0) then
					usedFree = true
					data.SpinFreeAt = os.time() + LuckySpinConfig.FreeCooldown
				elseif (data.SpinTickets or 0) > 0 then
					data.SpinTickets -= 1
				else
					return { ok = false, reason = "No spins left", State = state() }
				end
				local total = LuckySpinConfig.TotalWeight()
				local r = math.random() * total
				local chosenIdx = 1
				for i, slice in ipairs(LuckySpinConfig.Slices) do
					r -= slice.Weight
					if r <= 0 then
						chosenIdx = i
						break
					end
				end
				local slice = LuckySpinConfig.Slices[chosenIdx]
				local amount = LuckySpinConfig.AmountFor(slice, DataService.ComputeMoneyPerSecond(player), data.Level, data.MachineLevel)
				if slice.Kind == "Cash" then
					DataService.AddMoney(player, amount)
				elseif slice.Kind == "Power" then
					DataService.AddPower(player, amount)
				elseif slice.Kind == "Spins" then
					data.SpinTickets = (data.SpinTickets or 0) + (slice.Count or 1)
				elseif slice.Kind == "Luck" then
					data.LuckCharges = (data.LuckCharges or 0) + (slice.Count or 3)
				elseif slice.Kind == "Jackpot" then
					local sid = LuckySpinConfig.JackpotSpearId
					if sid and not data.OwnedSpears[sid] then
						DataService.GrantSpear(player, sid)
					else
						data.SpinTickets += LuckySpinConfig.DuplicateJackpot.Spins
						data.LuckCharges += LuckySpinConfig.DuplicateJackpot.LuckCharges
					end
				end
				DataService.SyncAttributes(player)
				return { ok = true, Index = chosenIdx, Amount = amount, Key = slice.Key, UsedFree = usedFree, State = state() }
			end
			return { ok = false }
		end
	end

	local offlineRemote = Remotes:FindFirstChild("OfflineIncome")
	if offlineRemote and offlineRemote:IsA("RemoteFunction") then
		offlineRemote.OnServerInvoke = function(player, action, id)
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			local pending = refreshOfflinePending(player, data)
			if action == "State" then
				return { ok = true, pending = pending }
			elseif action == "Claim" then
				if not pending then return { ok = false, reason = "none" } end
				if id ~= pending.id then return { ok = false, reason = "stale" } end
				local amount = pending.amount
				data.OfflinePending = nil
				-- Restart the away clock so the same absence cannot be
				-- recomputed and claimed a second time.
				data.LastLeaveAt = os.time()
				player:SetAttribute("OfflinePending", nil)
				DataService.AddMoney(player, amount)
				DataService.SyncAttributes(player)
				return { ok = true, amount = amount }
			elseif action == "Double" then
				if not pending then return { ok = false, reason = "none" } end
				if id ~= pending.id then return { ok = false, reason = "stale" } end
				-- The x2 product has no receipt handler yet and paid sales
				-- are gated off in ProductCatalog.
				return { ok = false, reason = "paid_disabled" }
			end
			return { ok = false }
		end
	end

	local questsRemote = Remotes:FindFirstChild("Quests")
	if questsRemote and questsRemote:IsA("RemoteFunction") then
		questsRemote.OnServerInvoke = function(player, action, slot)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local q = ensureQuests(data)
			if action == "State" then
				return questPayload(player, data)
			elseif action == "Claim" then
				local target = nil
				for _, item in ipairs(q.items) do
					if item.slot == slot or item.id == slot then
						target = item
						break
					end
				end
				if not target or target.claimed or target.progress < target.need then
					return { ok = false }
				end
				target.claimed = true
				for _, r in ipairs(target.reward) do
					if r.Kind == "Money" then
						DataService.AddMoney(player, r.Amount or 5000)
					elseif r.Kind == "Boost" then
						DataService.AddBoost(player, r.Boost, (r.Minutes or 10) * 60)
					elseif r.Kind == "VoidCharge" then
						data.LuckCharges = (data.LuckCharges or 0) + (r.Count or 1)
					end
				end
				DataService.SyncAttributes(player)
				local p = questPayload(player, data)
				pushUpdates(player)
				return p
			elseif action == "ClaimBonus" then
				if q.bonusClaimed then return { ok = false } end
				for _, item in ipairs(q.items) do
					if not item.claimed then return { ok = false } end
				end
				q.bonusClaimed = true
				DataService.AddMoney(player, 50000)
				DataService.AddBoost(player, "Power", 900)
				DataService.SyncAttributes(player)
				local p = questPayload(player, data)
				pushUpdates(player)
				return p
			end
			return { ok = false }
		end
	end

	local guildRemote = Remotes:FindFirstChild("HunterGuild")
	if guildRemote and guildRemote:IsA("RemoteFunction") then
		guildRemote.OnServerInvoke = function(player, action, arg)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local g = ensureGuild(data)
			if action == "State" then
				return guildPayload(player, data)
			elseif action == "Claim" then
				local idx = tonumber(arg)
				local c = idx and g.contracts[idx]
				if not c or c.claimed or c.p < c.n then
					return { ok = false }
				end
				c.claimed = true
				data.HunterTokens = (data.HunterTokens or 0) + (c.r or 10)
				local p = guildPayload(player, data)
				pushUpdates(player)
				return p
			elseif action == "Reroll" then
				if (g.rr or 0) <= 0 then return { ok = false } end
				g.rr -= 1
				g.contracts = freshGuildContracts() -- actually reroll (was a no-op)
				local p = guildPayload(player, data)
				pushUpdates(player)
				return p
			elseif action == "Buy" then
				local sp = HunterGuildConfig.GetSpear(arg)
				if not sp then return { ok = false } end
				if (data.HunterTokens or 0) < sp.Price then return { ok = false, reason = "tokens" } end
				if data.OwnedSpears[sp.SpearId] then return { ok = false, reason = "owned" } end
				data.HunterTokens -= sp.Price
				DataService.GrantSpear(player, sp.SpearId)
				local p = guildPayload(player, data)
				pushUpdates(player)
				return p
			end
			return guildPayload(player, data)
		end
	end

	local achRemote = Remotes:FindFirstChild("Achievements")
	if achRemote and achRemote:IsA("RemoteFunction") then
		achRemote.OnServerInvoke = function(player, action, arg)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			ensureAchievements(player, data)
			local st = data.AchState
			if action == "Equip" and type(arg) == "string" then
				-- The client sends the Title key. Resolve it to its
				-- achievement (entries are keyed by achievement Id) and
				-- only allow equipping titles actually claimed/owned.
				local ach = TitleConfig.ForTitle(arg) or TitleConfig.Get(arg)
				if not ach then return { ok = false, reason = "unclaimed" } end
				local entry = type(st.a) == "table" and st.a[ach.Id]
				local owned = false
				if type(st.t) == "table" then
					for _, titleKey in ipairs(st.t) do
						if titleKey == ach.Title then
							owned = true
							break
						end
					end
				end
				if not (entry and entry.s == "claimed" or owned) then
					return { ok = false, reason = "unclaimed" }
				end
				data.EquippedTitle = ach.Title
				st.eq = ach.Title
				DataService.SyncAttributes(player)
				return { ok = true, eq = ach.Title, state = st }
			elseif action == "Unequip" then
				data.EquippedTitle = ""
				st.eq = ""
				DataService.SyncAttributes(player)
				return { ok = true, eq = "", state = st }
			elseif action == "Claim" and type(arg) == "string" then
				local ach = TitleConfig.ForTitle(arg) or TitleConfig.Get(arg)
				if not ach then return { ok = false } end
				local entry = type(st.a) == "table" and st.a[ach.Id]
				if entry and entry.s == "claimed" then
					DataService.SyncAttributes(player)
					return { ok = true, state = st }
				end
				return { ok = false }
			elseif action == "Seen" then
				st.seen = true
				if type(st.a) == "table" then
					for _, entry in pairs(st.a) do
						if type(entry) == "table" then
							entry.n = nil
						end
					end
				end
				player:SetAttribute("AchievementsClaimable", 0)
				DataService.SyncAttributes(player)
				return { ok = true, state = st }
			elseif action == "Look" and type(arg) == "string" then
				if arg ~= "Classic" and arg ~= "Throne" then return { ok = false } end
				if st.eq ~= "Owner" and st.eq ~= "VIP" then return { ok = false, reason = "unclaimed" } end
				data.Settings = data.Settings or {}
				data.Settings.TitleLook = arg
				player:SetAttribute("TitleLook", arg)
				DataService.SyncAttributes(player)
				return { ok = true, state = st }
			elseif action == "Walk" and type(arg) == "string" then
				if data.EquippedTitle == "" or data.EquippedTitle == nil then return { ok = false, reason = "unclaimed" } end
				data.Settings = data.Settings or {}
				data.Settings.TitleWalk = arg == "On"
				player:SetAttribute("TitleWalk", arg == "On")
				DataService.SyncAttributes(player)
				return { ok = true, state = st }
			elseif action == "Face" and type(arg) == "string" then
				if data.EquippedTitle == "" or data.EquippedTitle == nil then return { ok = false, reason = "unclaimed" } end
				data.Settings = data.Settings or {}
				data.Settings.TitleFace = arg == "On"
				player:SetAttribute("TitleFace", arg == "On")
				DataService.SyncAttributes(player)
				return { ok = true, state = st }
			end
			DataService.SyncAttributes(player)
			return { ok = true, state = st }
		end
	end

	local chestRemote = Remotes:FindFirstChild("CommunityChest")
	if chestRemote and chestRemote:IsA("RemoteFunction") then
		-- Server-side membership check. Returns (isMember, known). The
		-- reward stays disabled until CommunityChestConfig.Enabled is set
		-- with the Stilledev group id configured.
		local function chestMembership(player)
			local groupId = tonumber(CommunityChestConfig.GroupId) or 0
			if CommunityChestConfig.Enabled ~= true or groupId <= 0 then
				return false, false
			end
			local ok, isMember = pcall(function()
				return player:IsInGroupAsync(groupId)
			end)
			if not ok then return false, false end
			return isMember == true, true
		end
		chestRemote.OnServerInvoke = function(player, action)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local member, known = chestMembership(player)
			if action == "Claim" then
				if data.CommunityChestClaimed then
					return { ok = false, reason = "claimed" }
				end
				if CommunityChestConfig.Enabled ~= true then
					return { ok = false, reason = "unavailable", member = member, known = known }
				end
				if not known then
					return { ok = false, reason = "busy", member = member, known = known }
				end
				if not member then
					return { ok = false, reason = "notMember", member = member, known = known }
				end
				local petCount = 0
				for _ in pairs(data.Pets or {}) do
					petCount += 1
				end
				if petCount >= (tonumber(data.BackpackCap) or 50) then
					return { ok = false, reason = "full", member = member, known = known }
				end
				local pool = CommunityChestConfig.PetPool or { "Forest_5" }
				local pid = pool[math.random(1, #pool)]
				local pet = DataService.AddPet(player, pid, "Normal", "Normal")
				if not pet then
					return { ok = false, reason = "full", member = member, known = known }
				end
				data.CommunityChestClaimed = true
				DataService.AddMoney(player, 5000)
				DataService.SyncAttributes(player)
				local cfg = PetConfig.Get(pid)
				return {
					ok = true,
					petId = pid,
					petName = cfg and (cfg.DisplayName or cfg.Name) or pid,
					cash = 5000,
					member = true,
					known = true,
				}
			end
			return {
				ok = true,
				claimed = data.CommunityChestClaimed == true,
				member = member,
				known = known,
				enabled = CommunityChestConfig.Enabled == true,
			}
		end
	end

	local engagement = Remotes:FindFirstChild("Engagement")
	if engagement and engagement:IsA("RemoteFunction") then
		engagement.OnServerInvoke = function(player, action)
			if action == "Projected" then
				local daily = OfflineIncomeConfig.ProjectedDaily(DataService.ComputeMoneyPerSecond(player))
				-- The client reads `amount`; keep `daily` for compatibility.
				return { ok = true, daily = daily, amount = daily }
			end
			return { ok = true }
		end
	end

	-- Feedback / FeedbackAdmin are owned by AdminService (which stores the
	-- submitted items). Duplicate handlers here previously raced it.
end

return ProgressionService
