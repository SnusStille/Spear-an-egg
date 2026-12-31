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
				{ d = "Easy", k = "Throws", n = 15, p = 0, r = 10, s = day * 100 + 1, text = "Complete 15 throws", claimed = false },
				{ d = "Medium", k = "World", n = 80, p = 0, r = 20, s = day * 100 + 2, text = "Hatch 80 creatures in Meadow", claimed = false },
				{ d = "Hard", k = "Size", n = 20, p = 0, r = 40, s = day * 100 + 3, text = "Hatch 20 Giant+ creatures", claimed = false },
				{ d = "Challenge", k = "Giant", n = 6, p = 0, r = 80, s = day * 100 + 4, text = "Help break 6 giant eggs", claimed = false },
			},
		}
	end
	return data.HunterGuild
end

local function replaceContract(guild, contract)
	-- Use the configured minimum time per difficulty and normal throw cycle.
	-- Keep the slot's reward and require a new sequence for every replacement.
	local diff = HunterGuildConfig.Diff[contract.d]
	local cycle = HunterGuildConfig.Cycle
	local seconds = cycle.Base + cycle.Cinematic
	local minutes = if contract.d == "Easy" then HunterGuildConfig.FirstEasyMinutes else diff.MinMinutes
	local count = math.clamp(math.ceil(minutes * 60 / seconds), diff.MinCount, HunterGuildConfig.MaxCount)
	contract.k = if contract.k == "Throws" then "Tier" else "Throws"
	contract.a = if contract.k == "Tier" then { tier = "Rare" } else nil
	contract.n = count
	contract.p = 0
	contract.s = guild.day * 100 + 10 + guild.rr
	contract.text = HunterGuildConfig.Describe(contract)
	guild.rr -= 1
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
	local rare = kind == "hatch" and extra and (QuestConfig.RarityOrder[extra.rarity] or 0) >= QuestConfig.RarityOrder.Rare
	local changed = false
	for _, item in ipairs(q.items) do
		if not item.claimed then
			if kind == "throw" and item.id == "Throw" then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			elseif kind == "hatch" and item.id == "Hatch" then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			elseif item.id == "HatchRare" and rare then
				item.progress = math.min(item.need, item.progress + 1)
				changed = true
			end
		end
	end
	for _, c in ipairs(g.contracts) do
		if not c.claimed then
			if (kind == "throw" and c.k == "Throws") or (c.k == "Tier" and rare) then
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
	if kind == "hatch" and extra then
		DataService.Achievements.RecordHatch(data, extra.rarity)
	end
	DataService.Achievements.Sync(player, data)
	if changed then pushUpdates(player) end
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
			if not DataService.Allow(player, "dailyRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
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
				if dayArg ~= nextDay then return { ok = false, msg = "Please reopen Daily Rewards." } end
				if os.time() < (data.DailyNextAt or 0) then
					return { ok = false, msg = "Come back tomorrow!" }
				end
				if nextDay > DailyRewardConfig.LastDay() then
					return { ok = false, msg = "All claimed!" }
				end
				local tpl = DailyRewardConfig.Get(nextDay)
				if not tpl then return { ok = false, msg = "Invalid day" } end
				local mps = DataService.ComputeMoneyPerSecond(player)
				local rewards = tpl.Items or {}
				if rewards[1] and rewards[1].Kind == "Spear" and data.OwnedSpears[rewards[1].SpearId] then
					rewards = DailyRewardConfig.OwnedSpearSubstitute
				end
				local items = {}
				for _, template in ipairs(rewards) do
					local item = table.clone(template)
					table.insert(items, item)
					if item.Kind == "Money" then
						local amt = DailyRewardConfig.MoneyFor(item.Minutes or 15, mps, data.Level)
						item.Amount = amt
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
			if not DataService.Allow(player, "luckySpin", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local function state()
				return {
					Tickets = data.SpinTickets or 0,
					FreeAt = data.SpinFreeAt or 0,
					Now = os.time(),
					SpinsEnabled = LuckySpinConfig.SpinsEnabled(),
					PaidEnabled = false, PaidAllowed = false,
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
				local meta = DataService.Meta[player]
				if not meta or not meta.loadedOK or meta.poisoned or meta.closing or not LuckySpinConfig.SpinsEnabled() then
					return { ok = false, reason = "Unavailable" }
				end
				local duplicate = false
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
						duplicate = true
						data.SpinTickets += LuckySpinConfig.DuplicateJackpot.Spins
						data.LuckCharges += LuckySpinConfig.DuplicateJackpot.LuckCharges
					end
				end
				DataService.SyncAttributes(player)
				return { ok = true, Index = chosenIdx, Amount = amount, Key = slice.Key, UsedFree = usedFree, Duplicate = duplicate, State = state() }
			end
			return { ok = false }
		end
	end

	local offlineRemote = Remotes:FindFirstChild("OfflineIncome")
	if offlineRemote and offlineRemote:IsA("RemoteFunction") then
		offlineRemote.OnServerInvoke = function(player, action, id)
			if not DataService.Allow(player, "offlineRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data, meta = DataService.Get(player), DataService.Meta[player]
			if not data or not meta or not meta.loadedOK or meta.poisoned or meta.closing then
				return { ok = false, reason = "busy" }
			end
			local pending = meta.offline
			if action == "State" then return { ok = true, pending = pending } end
			if action ~= "Claim" or not pending then return { ok = false, reason = "none" } end
			if id ~= pending.id or data.OfflineBank ~= pending.amount then return { ok = false, reason = "stale" } end
			-- No yield between consuming the token and crediting the same profile.
			meta.offline, data.OfflineBank = nil, 0
			DataService.AddMoney(player, pending.amount)
			player:SetAttribute("OfflinePending", nil)
			return { ok = true, amount = pending.amount }
		end
	end

	local questsRemote = Remotes:FindFirstChild("Quests")
	if questsRemote and questsRemote:IsA("RemoteFunction") then
		questsRemote.OnServerInvoke = function(player, action, slot, day)
			if not DataService.Allow(player, "questsRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local q = ensureQuests(data)
			if (action == "Claim" and day ~= q.day) or (action == "ClaimBonus" and slot ~= q.day) then
				return { ok = false, state = questPayload(player, data), msg = "Your daily quests have refreshed." }
			end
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
				return { ok = true, state = p, items = target.reward }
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
				return { ok = true, state = p, items = p.bonus.reward }
			end
			return { ok = false }
		end
	end

	local guildRemote = Remotes:FindFirstChild("HunterGuild")
	if guildRemote and guildRemote:IsA("RemoteFunction") then
		guildRemote.OnServerInvoke = function(player, action, arg, seq)
			if not DataService.Allow(player, "guildRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			local g = ensureGuild(data)
			if action == "State" then
				return guildPayload(player, data)
			elseif action == "Claim" or action == "Replace" then
				local contract
				for _, candidate in ipairs(g.contracts) do
					if candidate.d == arg and candidate.s == seq then contract = candidate break end
				end
				if not contract or contract.claimed then
					local state = guildPayload(player, data)
					state.ok, state.reason = false, "stale"
					return state
				end
				local reward = 0
				if action == "Claim" then
					if contract.p < contract.n then return { ok = false, reason = "incomplete" } end
					contract.claimed = true
					reward = contract.r
					data.HunterTokens = (data.HunterTokens or 0) + reward
					player:SetAttribute("HunterTokens", data.HunterTokens)
				else
					if (g.rr or 0) <= 0 or contract.p >= contract.n then return { ok = false } end
					replaceContract(g, contract)
				end
				local p = guildPayload(player, data)
				p.reward = reward
				pushUpdates(player)
				return p
			elseif action == "Buy" then
				local sp = HunterGuildConfig.GetSpear(arg)
				if not sp then return { ok = false } end
				if (data.HunterTokens or 0) < sp.Price then return { ok = false, reason = "tokens" } end
				if data.OwnedSpears[sp.SpearId] then return { ok = false, reason = "owned" } end
				data.HunterTokens -= sp.Price
				player:SetAttribute("HunterTokens", data.HunterTokens)
				DataService.GrantSpear(player, sp.SpearId)
				local p = guildPayload(player, data)
				pushUpdates(player)
				return p
			end
			return { ok = false }
		end
	end

	local achRemote = Remotes:FindFirstChild("Achievements")
	if achRemote and achRemote:IsA("RemoteFunction") then
		achRemote.OnServerInvoke = function(player, action, arg)
			if not DataService.Allow(player, "achRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			return DataService.Achievements.Handle(player, data, action, arg)
		end
	end

	local chestRemote = Remotes:FindFirstChild("CommunityChest")
	if chestRemote and chestRemote:IsA("RemoteFunction") then
		local groups = game:GetService("GroupService")
		local pets = require(Shared:WaitForChild("PetConfig"))
		local requests = setmetatable({}, { __mode = "k" })
		chestRemote.OnServerInvoke = function(player, action)
			if not DataService.Allow(player, "chestRemote", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			local id = CommunityChestConfig.GroupId
			if id == 0 and action == "Dispatch" then
				-- SECURITY: a separate one-time field letter, never a group membership claim.
				local meta = DataService.Meta[player]
				if
					not data
					or not meta
					or not meta.loadedOK
					or meta.poisoned
					or meta.closing
					or not data.VoidResearch
				then
					return { ok = false }
				end
				local map = workspace:FindFirstChild("Map")
				local lobby = map and map:FindFirstChild("Lobby")
				local vault = lobby and lobby:FindFirstChild("CommunityVault")
				local pad = vault and vault:FindFirstChild("ChestPad")
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if
					not root
					or not hum
					or hum.Health <= 0
					or not pad
					or (root.Position - pad.Position).Magnitude > 14
				then
					return { ok = false }
				end
				if data.VoidResearch.ExpeditionGift then
					return { ok = false, claimed = true }
				end
				data.VoidResearch.ExpeditionGift = true
				data.SpinTickets = (data.SpinTickets or 0) + 1
				DataService.SyncAttributes(player)
				return { ok = true }
			end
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
			if not DataService.Allow(player, "engagement", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			if action == "Projected" then
				return { ok = true, daily = OfflineIncomeConfig.ProjectedDaily(DataService.ComputeMoneyPerSecond(player)) }
			end
			return { ok = true }
		end
	end

	-- AdminService owns both feedback remotes.
end

return ProgressionService
