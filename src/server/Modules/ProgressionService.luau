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

local function ensureGuild(data)
	local day = utcDay()
	if not data.HunterGuild or data.HunterGuild.day ~= day then
		data.HunterGuild = {
			day = day,
			rr = HunterGuildConfig.Replace.PerDay or 3,
			contracts = {
				{ d = "Easy", k = "Throws", n = 15, p = 0, r = 10, s = 1, text = "Complete 15 throws", claimed = false },
				{ d = "Medium", k = "World", n = 80, p = 0, r = 20, s = 2, text = "Hatch 80 creatures in Meadow", claimed = false },
				{ d = "Hard", k = "Size", n = 20, p = 0, r = 40, s = 3, text = "Hatch 20 Giant+ creatures", claimed = false },
				{ d = "Challenge", k = "Giant", n = 6, p = 0, r = 80, s = 4, text = "Help break 6 giant eggs", claimed = false },
			},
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
	if data.AchState and data.AchState.a then
		local a = data.AchState.a
		local function bump(key, amount)
			local entry = a[key]
			if entry then
				entry.p = math.min(entry.g, (entry.p or 0) + amount)
				if entry.p >= entry.g and entry.s == "locked" then
					entry.s = "ready"
					changed = true
				end
			end
		end
		if kind == "throw" then
			bump("Throws100", 1)
			bump("Throws10K", 1)
			bump("Throws100K", 1)
		elseif kind == "hatch" then
			bump("Hatch10", 1)
			bump("Hatch1K", 1)
			bump("Hatch10K", 1)
			if extra and extra.rarity == "Mythic" then bump("FirstMythic", 1) end
			if extra and extra.rarity == "Secret" then bump("FirstSecret", 1) end
			if extra and extra.rarity == "Cosmic" then bump("FirstCosmic", 1) end
		elseif kind == "giant" then
			bump("GiantEgg1", 1)
			bump("GiantEgg10", 1)
			bump("GiantEgg100", 1)
		end
	end
	if changed then
		DataService.SyncAttributes(player)
		pushUpdates(player)
	end
end

function ProgressionService.PushInitial(player)
	pushUpdates(player)
end

function ProgressionService.Init()
	table.insert(ThrowService.OnThrowComplete, function(player)
		ProgressionService.TrackProgress(player, "throw")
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
		offlineRemote.OnServerInvoke = function(player, action)
			if action == "State" then
				return { ok = true, pending = nil }
			elseif action == "Claim" then
				return { ok = false, reason = "none" }
			elseif action == "Double" then
				return { ok = false, reason = "none" }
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
			if action == "Equip" and type(arg) == "string" then
				-- Only titles for achievements actually claimed server-side
				-- may be equipped (previously any string was accepted).
				local entries = type(data.AchState) == "table" and data.AchState.a
				local entry = type(entries) == "table" and entries[arg]
				if not (entry and entry.s == "claimed") then
					return { ok = false, reason = "unclaimed" }
				end
				data.EquippedTitle = arg
				data.AchState.eq = arg
				DataService.SyncAttributes(player)
				return { ok = true, eq = arg }
			elseif action == "Unequip" then
				data.EquippedTitle = ""
				data.AchState.eq = ""
				DataService.SyncAttributes(player)
				return { ok = true, eq = "" }
			elseif action == "Claim" and type(arg) == "string" then
				local entry = data.AchState.a[arg]
				if entry and entry.s == "ready" then
					entry.s = "claimed"
					DataService.SyncAttributes(player)
					return { ok = true, state = data.AchState }
				end
				return { ok = false }
			elseif action == "Seen" then
				data.AchState.seen = true
				DataService.SyncAttributes(player)
				return { ok = true }
			end
			return { ok = true, state = data.AchState }
		end
	end

	local chestRemote = Remotes:FindFirstChild("CommunityChest")
	if chestRemote and chestRemote:IsA("RemoteFunction") then
		local groups = game:GetService("GroupService")
		local pets = require(Shared:WaitForChild("PetConfig"))
		local requests = setmetatable({}, { __mode = "k" })
		chestRemote.OnServerInvoke = function(player, action)
			local data = DataService.Get(player)
			local id = CommunityChestConfig.GroupId
			if id == 0 or not data or (action ~= "Claim" and action ~= "State") then return { ok = false } end
			if data.CommunityChestClaimed then
				return { ok = action == "State", claimed = true, known = false, reason = "claimed" }
			end
			local times = requests[player] or {}
			requests[player] = times
			if times.busy or os.clock() < (times[action] or 0) then return { ok = false, reason = "busy" } end
			times.busy = true
			times[action] = os.clock() + 1
			-- SECURITY: require a fresh server lookup, including after the join prompt.
			local ok, memberships = pcall(groups.GetGroupsAsync, groups, player.UserId)
			times.busy = nil
			local meta = DataService.Meta[player]
			if not ok or not meta or not meta.loadedOK or meta.poisoned or meta.closing or data ~= DataService.Get(player) then
				return { ok = false }
			end
			local member = false
			for _, group in ipairs(memberships) do
				if group.Id == id then member = true break end
			end
			if action == "State" then return { ok = true, claimed = false, member = member, known = true } end
			if not member then return { ok = false, reason = "notMember" } end
			if data.CommunityChestClaimed then return { ok = false, reason = "claimed" } end
			local pool = CommunityChestConfig.PetPool
			local pid = pool[math.random(1, #pool)]
			local cfg = pets.Get(pid)
			if not cfg then return { ok = false } end
			data.CommunityChestClaimed = true
			if not DataService.AddPet(player, pid, "Normal", "Normal") then
				data.CommunityChestClaimed = false
				return { ok = false, reason = "full" }
			end
			DataService.AddMoney(player, CommunityChestConfig.Cash)
			DataService.SyncAttributes(player)
			return { ok = true, petId = pid, petName = cfg.DisplayName, cash = CommunityChestConfig.Cash }
		end
	end

	local engagement = Remotes:FindFirstChild("Engagement")
	if engagement and engagement:IsA("RemoteFunction") then
		engagement.OnServerInvoke = function(player, action)
			if action == "Projected" then
				return { ok = true, daily = OfflineIncomeConfig.ProjectedDaily(DataService.ComputeMoneyPerSecond(player)) }
			end
			return { ok = true }
		end
	end

	-- AdminService owns both feedback remotes.
end

return ProgressionService
