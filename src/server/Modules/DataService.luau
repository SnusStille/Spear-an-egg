local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local NumberFormat = require(Shared:WaitForChild("NumberFormat"))
local PowerConfig = require(Shared:WaitForChild("PowerConfig"))
local EconomyConfig = require(Shared:WaitForChild("EconomyConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local FarmConfig = require(Shared:WaitForChild("Farm"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local PlotConfig = require(Shared:WaitForChild("PlotConfig"))
local ZoneConfig = require(Shared:WaitForChild("ZoneConfig"))
local IndexConfig = require(Shared:WaitForChild("IndexConfig"))
local ThrowTargeting = require(Shared:WaitForChild("ThrowTargeting"))
local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local DailyRewardConfig = require(Shared:WaitForChild("DailyRewardConfig"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))
local VipConfig = require(Shared:WaitForChild("VipConfig"))

-- =====================================================================
-- Persistence configuration (Stilledev production hardening)
-- =====================================================================
-- Schema: profile tables carry `_schema`. Bump SCHEMA_VERSION when the
-- shape changes and teach migrateProfile() below to upgrade old saves.
local SCHEMA_VERSION = 12
local Offline = require(Shared:WaitForChild("OfflineIncomeConfig"))
local LOAD_MAX_ATTEMPTS = 4
local SAVE_MAX_ATTEMPTS = 3
local AUTOSAVE_INTERVAL_SECONDS = 180
local SESSION_HEARTBEAT_SECONDS = 45
-- Session locking: one live server "owns" a profile at a time. Locks are
-- timestamped and expire after SESSION_STALE_SECONDS without heartbeat
-- (covers crashed servers). Set to false only if lock behaviour must be
-- bypassed in an emergency — this re-opens cross-server dupe windows.
local SESSION_LOCK_ENABLED = true
local SESSION_STALE_SECONDS = 90
local SESSION_ACQUIRE_TIMEOUT_SECONDS = 45

local DataService = {}
DataService.EventBoosts = { Luck = 1, Money = 1, XP = 1 }
DataService.Profiles = {}
-- Per-player persistence metadata (kept OUT of the saved profile table):
-- { loadedOK = bool, poisoned = bool } — poisoned profiles (failed load /
-- failed session lock) must NEVER be saved over real data.
DataService.Meta = {}
DataService.IsStudio = RunService:IsStudio()
-- NOTE: DataStores are per-experience. This experience launches fresh under
-- the Stilledev account, so the store was renamed from the legacy
-- "SpearAndHatch_v1" (previous owner's universe) to "SpearAnEgg_v1".
DataService.Store = if not DataService.IsStudio then DataStoreService:GetDataStore("SpearAnEgg_v1") else nil
DataService.SessionStore = if not DataService.IsStudio then DataStoreService:GetDataStore("SpearAnEgg_sessions") else nil
local SERVER_JOB_ID = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false)
DataService.Callbacks = {
	OnMoneyChanged = {},
	OnPowerChanged = {},
	OnWorldUnlocked = {},
	OnPetAdded = {},
	OnStatsChanged = {},
}

local settingDefaults = {
	AutoTrainOn = false,
	AutoSkipOn = false,
	AutoSkipKeepRare = true,
	SpearAutoEquipped = true,
	ShowMyPets = true,
	ShowOtherPets = true,
	FullCreatureSize = true,
	CreatureGifts = true,
	MusicVolume = 1,
	SfxVolume = 1,
	PerformanceMode = false,
	QHKeep_Divine = true,
	QHKeep_Secret = true,
	QHKeep_Titan = false,
	QHKeep_Universe = false,
	PadVibration = true,
	ThrowTarget = 0,
	TitleWalk = true,
	TitleFace = true,
	TitleLook = "Throne",
	PerfSet = false,
	PerfAuto = "",
}

local function defaultAchState()
	return { a = {}, eq = "", seen = true }
end

local function createDefaultData()
	return {
		Money = 0,
		Power = 0,
		Level = 1,
		XP = 0,
		PlotLevel = 1,
		MachineLevel = 0,
		BackpackCap = PlotConfig.BackpackCapacity or 50,
		EquippedSpearId = SpearCatalog.Economy.StarterSpearId or "Master_Spear",
		OwnedSpears = { [SpearCatalog.Economy.StarterSpearId or "Master_Spear"] = true },
		UnlockedWorlds = { Meadow = true },
		Farm = { Shell = "", Times = {}, Zone = 1, Progress = 0, Fruit = {}, Giant = {}, Harvests = {}, Blooms = 0, Dry = 0, Basket = { Day=0, Mask=0 } },
		Pets = {},
		PlacedPets = {},
		DiscoveredPets = {},
		MutationIndex = {},
		IndexClaims = {},
		IndexPetClaims = {},
		Hotbar = "",
		TutorialStep = 1,
		LuckCharges = 0,
		VoidPaid = 0,
		SpinTickets = 0,
		SpinFreeAt = 0,
		DailyClaimed = 0,
		DailyNextAt = 0,
		DailyAutoSeen = -1,
		HunterTokens = 0,
		GiantEggsBroken = 0,
		GiantEggGoldIn = 10,
		TotalThrows = 0,
		TotalPerfectThrows = 0,
		TotalHatches = 0,
		BestLuck = 1,
		PlaytimeSeconds = 0,
		LastLeaveAt = 0,
		OfflineBank = 0,
		TotalRobuxSpent = 0,
		Boosts = { Luck = 0, Money = 0, Power = 0 },
		UpdateLogSeen = 0,
		UpdateLogCodes = "|",
		CommunityChestClaimed = false,
		AchState = defaultAchState(),
		EquippedTitle = "",
		HunterGuild = nil,
		Quests = nil,
		Settings = table.clone(settingDefaults),
		OwnedPasses = {},
		PurchasedSpearsSeen = {},
		-- MarketplaceService PurchaseIds already granted (ProcessReceipt
		-- idempotency — Roblox may deliver the same receipt twice).
		ProcessedPurchases = {},
		SantaEggs = {}, -- sealed results, only the count is replicated
		VoidResearch = { Notes = {}, Crystals = {}, DragonMilestones = {}, Starhearts = 0, Wins = 0, Eggs = 0, Hunts = 0, LastDragon = 0, Pickaxe = false, Rewarded = false },
		-- Paid training-bubble credits (stocked ONLY by ProcessReceipt for
		-- the TrainBubble product; consumed by TrainingService buyPaid).
		TrainBubbleCredit = 0,
		_schema = SCHEMA_VERSION,
	}
end

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function ensureStringValue(parent, name, value)
	local sv = parent:FindFirstChild(name)
	if not sv then
		sv = Instance.new("StringValue")
		sv.Name = name
		sv.Parent = parent
	end
	sv.Value = tostring(value or "")
	return sv
end

local function ensureBoolValue(parent, name, value)
	local bv = parent:FindFirstChild(name)
	if not bv then
		bv = Instance.new("BoolValue")
		bv.Name = name
		bv.Parent = parent
	end
	bv.Value = value == true
	return bv
end

-- SECURITY: limits are per session and channel. Only server code chooses the key.
function DataService.Allow(player, channel, rate, capacity)
	local meta = DataService.Meta[player]
	if not meta or not meta.loadedOK or meta.poisoned or meta.closing or meta.loading then return false end
	local now = os.clock()
	meta.buckets = meta.buckets or {}
	local bucket = meta.buckets[channel] or { at = now, left = capacity }
	bucket.left = math.min(capacity, bucket.left + math.max(0, now - bucket.at) * rate)
	bucket.at = now
	meta.buckets[channel] = bucket
	if bucket.left < 1 then return false end
	bucket.left -= 1
	return true
end

function DataService.Get(player)
	local meta = DataService.Meta[player]
	if meta and (meta.closing or meta.loading or meta.poisoned) then return nil end
	return DataService.Profiles[player]
end

function DataService.ComputeLuck(player)
	local data = DataService.Profiles[player]
	if not data then return 1 end
	local spear = SpearCatalog.Get(data.EquippedSpearId)
	local spearLuck = SpearCatalog.LuckFor(spear, function(id)
		return data.OwnedSpears[id] == true
	end) or 1
	local claimedWorlds = {}
	for w, ok in pairs(data.IndexClaims) do
		if ok then table.insert(claimedWorlds, w) end
	end
	local indexLuck = IndexConfig.LuckMultiplier(claimedWorlds)
	local friendCount = tonumber(player:GetAttribute("FriendBoostCount")) or 0
	local friendMult = 1 + math.min(friendCount, 5) * 0.1
	local boostMult = if (tonumber(data.Boosts.Luck) or 0) > 0 then 2 else 1
	local total = spearLuck * indexLuck * friendMult * boostMult
	if data.OwnedPasses and data.OwnedPasses["2xLuck"] then
		total *= 2
	end
	return total * DataService.EventBoosts.Luck, indexLuck
end

function DataService.ComputeMoneyPerSecond(player, permanentOnly)
	local data = DataService.Profiles[player]
	if not data then return 0 end
	local total = 0
	local plotMult = EconomyConfig.PlotIncomeMultiplier(data.PlotLevel)
	for uid in pairs(data.PlacedPets) do
		local pet = data.Pets[uid]
		if pet then
			local base = tonumber(pet.Income) or 0
			total += base
		end
	end
	total *= plotMult
	if not permanentOnly and (tonumber(data.Boosts.Money) or 0) > 0 then
		total *= 2
	end
	if data.OwnedPasses and data.OwnedPasses["2xMoney"] then
		total *= 2
	end
	return if permanentOnly then total else total * DataService.EventBoosts.Money
end

function DataService.ComputeTrainMult(player)
	local data = DataService.Profiles[player]
	if not data then return 1 end
	local mult = SpearCatalog.TrainingPowerMult(data.EquippedSpearId)
	if (tonumber(data.Boosts.Power) or 0) > 0 then
		mult *= 2
	end
	if data.OwnedPasses and data.OwnedPasses["VIP"] then
		mult *= 1.25
	end
	if data.OwnedPasses and data.OwnedPasses["2xPower"] then
		mult *= 2
	end
	if data.OwnedPasses and data.OwnedPasses["2xTrainSpeed"] then
		mult *= 2
	end
	return mult
end

function DataService.SyncLeaderstats(player)
	local data = DataService.Profiles[player]
	if not data then return end
	local ls = player:FindFirstChild("leaderstats")
	if not ls then return end
	local mps = DataService.ComputeMoneyPerSecond(player)
	ensureStringValue(ls, "Money", NumberFormat.Abbreviate(data.Money))
	ensureStringValue(ls, "Throw Power", NumberFormat.Abbreviate(data.Power))
	ensureStringValue(ls, "Money/s", NumberFormat.Abbreviate(mps))
end

-- Catalog keys differ from the historical profile keys. Keep the saved format.
local passAttributes = {
	x2Cash = "2xMoney",
	x2Power = "2xPower",
	x2Luck = "2xLuck",
	x2Speed = "2xTrainSpeed",
	AutoSkip = "AutoSkip",
	AutoTrain = "AutoTrain",
	VIP = "VIP",
}

function DataService.SyncAttributes(player)
	local data = DataService.Profiles[player]
	if not data then return end
	for key, field in pairs(passAttributes) do
		player:SetAttribute("Pass_" .. key, data.OwnedPasses and data.OwnedPasses[field] == true or false)
	end
	local luck, indexLuck = DataService.ComputeLuck(player)
	local mps = DataService.ComputeMoneyPerSecond(player)
	local trainMult = DataService.ComputeTrainMult(player)
	local xpNext = EconomyConfig.XPToNext(data.Level)
	local unlockedList = {}
	for _, z in ipairs(ZoneConfig.Zones) do
		if data.UnlockedWorlds[z.Id] then
			table.insert(unlockedList, z.Id)
		end
	end
	local placedList = {}
	for uid in pairs(data.PlacedPets) do
		if data.Pets[uid] then
			table.insert(placedList, uid)
		end
	end
	local claimsList = {}
	for w, v in pairs(data.IndexClaims) do
		if v then table.insert(claimsList, w) end
	end
	local petClaimsList = {}
	for pid, v in pairs(data.IndexPetClaims) do
		if v then table.insert(petClaimsList, pid) end
	end
	local claimableCount = 0
	for pid in pairs(data.DiscoveredPets) do
		if not data.IndexPetClaims[pid] and IndexConfig.DiscoveryCashFor(pid) > 0 then
			claimableCount += 1
		end
	end
	for _, z in ipairs(ZoneConfig.Zones) do
		if not data.IndexClaims[z.Id] and IndexConfig.IsClaimableWorld(z.Id) then
			local worldPets = PetConfig.GetWorldPets(z.Id)
			local allFound = #worldPets > 0
			for _, wp in ipairs(worldPets) do
				if not data.DiscoveredPets[wp.Id] then
					allFound = false
					break
				end
			end
			if allFound then claimableCount += 1 end
		end
	end
	local machineLvl = math.max(0, math.floor(tonumber(data.MachineLevel) or 0))
	local perHit = if PowerConfig.DirectPower then PowerConfig.PerHitAt(machineLvl) else EconomyConfig.MachineXP(math.max(machineLvl, 1))
	local dailyClaimable = data.DailyClaimed < DailyRewardConfig.LastDay() and os.time() >= (tonumber(data.DailyNextAt) or 0)

	player:SetAttribute("Money", data.Money)
	player:SetAttribute("Power", data.Power)
	player:SetAttribute("Level", data.Level)
	player:SetAttribute("XP", data.XP)
	player:SetAttribute("XPNext", xpNext)
	player:SetAttribute("MoneyPerSecond", mps)
	player:SetAttribute("Luck", luck)
	player:SetAttribute("IndexLuckBonus", indexLuck)
	player:SetAttribute("PlotLevel", data.PlotLevel)
	player:SetAttribute("MachineLevel", machineLvl)
	player:SetAttribute("TrainPerHit", perHit)
	player:SetAttribute("TrainPowerMult", trainMult)
	player:SetAttribute("BackpackCap", data.BackpackCap)
	player:SetAttribute("EquippedSpearId", data.EquippedSpearId)
	player:SetAttribute("UnlockedWorlds", table.concat(unlockedList, ","))
	player:SetAttribute("PlacedPets", table.concat(placedList, ","))
	player:SetAttribute("VoidDragonWins", data.VoidResearch and data.VoidResearch.Wins or 0)
	player:SetAttribute("Hotbar", data.Hotbar or "")
	player:SetAttribute("HotbarCustom", (data.Hotbar or "") ~= "")
	player:SetAttribute("TutorialStep", data.TutorialStep)
	player:SetAttribute("LuckCharges", data.LuckCharges)
	player:SetAttribute("VoidPaid", data.VoidPaid)
	player:SetAttribute("SpinTickets", data.SpinTickets)
	player:SetAttribute("SpinFreeAt", data.SpinFreeAt)
	player:SetAttribute("DailyClaimed", data.DailyClaimed)
	player:SetAttribute("DailyNextAt", data.DailyNextAt)
	player:SetAttribute("DailyAutoSeen", data.DailyAutoSeen)
	player:SetAttribute("DailyClaimable", dailyClaimable)
	player:SetAttribute("DailyClockOffset", 0)
	player:SetAttribute("IndexClaims", table.concat(claimsList, ","))
	player:SetAttribute("IndexPetClaims", table.concat(petClaimsList, ","))
	player:SetAttribute("IndexClaimable", claimableCount)
	player:SetAttribute("GiantEggsBroken", data.GiantEggsBroken)
	player:SetAttribute("GiantEggGoldIn", data.GiantEggGoldIn)
	player:SetAttribute("UpdateLogSeen", data.UpdateLogSeen)
	player:SetAttribute("UpdateLogCodes", data.UpdateLogCodes)
	player:SetAttribute("CommunityChestClaimed", data.CommunityChestClaimed == true)
	player:SetAttribute("ExpeditionGift", data.VoidResearch and data.VoidResearch.ExpeditionGift == true)
	player:SetAttribute("QuestsOn", true)
	player:SetAttribute("HunterGuildOn", true)
	player:SetAttribute("SpinPaidAllowed", true)
	player:SetAttribute("PaidTradeAllowed", true)
	player:SetAttribute("StarterPackEligible", true)
	player:SetAttribute("SantaEggs", #data.SantaEggs)
	player:SetAttribute("DataSaving", if DataService.IsStudio then "studio" else "datastore")
	player:SetAttribute("DataLoaded", true)
	local now = os.time()
	for _, name in ipairs({ "Luck", "Money", "Power" }) do
		local left = math.max(0, math.ceil(data.Boosts[name] or 0))
		player:SetAttribute("Boost" .. name .. "Left", left)
		player:SetAttribute("BoostEnd_" .. name, if left > 0 then now + left else 0)
	end
	DataService.Achievements.Sync(player, data)
	for key in pairs(settingDefaults) do
		player:SetAttribute(key, data.Settings[key])
	end
	DataService.SyncLeaderstats(player)
end

function DataService.CreatePetInstance(player, uid, pet)
	local inv = ensureFolder(player, "PetInventory")
	local existing = inv:FindFirstChild(uid)
	if existing then existing:Destroy() end
	local sv = Instance.new("StringValue")
	sv.Name = uid
	sv.Value = pet.PetId
	sv:SetAttribute("GrowthXP", pet.GrowthXP or 0)
	sv:SetAttribute("Size", pet.Size or "Normal")
	sv:SetAttribute("Visual", pet.Visual or "Normal")
	sv:SetAttribute("Starheart", pet.Starheart == true)
	sv:SetAttribute("Sunbloom", pet.Sunbloom == true)
	sv:SetAttribute("Locked", pet.Locked == true)
	sv:SetAttribute("Income", tonumber(pet.Income) or 0)
	sv:SetAttribute("Bonus", tonumber(pet.Bonus) or 0)
	sv:SetAttribute("T", tonumber(pet.T) or os.time())
	sv:SetAttribute("Fresh", pet.Fresh == true)
	sv.Parent = inv
	return sv
end

-- Update on inventory changes only. Never let a purchased creature amplify
-- itself or another exclusive. Retain the starter baseline for an empty bag.
local function refreshExclusiveIncome(player, data)
	local best, bestId = 4, "Meadow_1"
	local exclusive = {}
	for uid, pet in pairs(data.Pets) do
		if type(pet.PetId) == "string" and string.sub(pet.PetId, 1, 5) == "Rift_" then
			if (tonumber(pet.Bonus) or 0) > 0 then exclusive[uid] = pet end
		elseif pet.PetId then
			local cfg = PetConfig.Get(pet.PetId)
			local base = if cfg and not cfg.Limited then PetConfig.GetMoneyPerSecond(cfg) else 0
			if base > best then best, bestId = base, pet.PetId end
		end
	end
	player:SetAttribute("RiftRefIncome", best)
	player:SetAttribute("RiftRefPet", bestId)
	local inventory = player:FindFirstChild("PetInventory")
	for uid, pet in pairs(exclusive) do
		local income = PetConfig.RiftIncome(pet.PetId, best, pet.Bonus) * (if pet.Starheart then 1.5 else 1)
			* (if pet.Sunbloom then FarmConfig.BloomMultiplier else 1)
		if pet.Income ~= income then
			pet.Income = income
			local value = inventory and inventory:FindFirstChild(uid)
			if value then value:SetAttribute("Income", income) end
		end
	end
end

function DataService.RecordMutation(player, pet)
	local data = DataService.Profiles[player]
	local petId, s, v = pet.PetId, pet.Size or "Normal", pet.Visual or "Normal"
	local mutFolder = ensureFolder(player, "MutationIndex")
	local mutKey = petId .. "|" .. s .. "|" .. v
	if not data.MutationIndex[mutKey] then
		data.MutationIndex[mutKey] = true
		ensureBoolValue(mutFolder, mutKey, true)
	end
end

function DataService.AddPet(player, petId, size, visual, opts)
	local data = DataService.Profiles[player]
	if not data then return nil end
	local cfg = PetConfig.Get(petId)
	if not cfg then return nil end
	opts = opts or {}
	local s = if MutationConfig.IsSize(size) then size else "Normal"
	local v = if MutationConfig.IsVisual(visual) then visual else "Normal"
	local uid = opts.Uid or HttpService:GenerateGUID(false)
	if data.Pets[uid] then return nil end
	local baseIncome = PetConfig.GetMoneyPerSecond(cfg) or 4
	local income = MutationConfig.Apply(baseIncome, s, v)
	local shouldLock = opts.Locked
	if shouldLock == nil then
		shouldLock = MutationConfig.ShouldAutoLock({ S = s, V = v })
	end
	local pet = {
		Uid = uid,
		PetId = petId,
		Size = s,
		Visual = v,
		Income = income,
		Locked = shouldLock == true,
		T = os.time(),
		Fresh = opts.Fresh == true,
		Bonus = opts.Bonus or 0,
	}
	data.Pets[uid] = pet
	refreshExclusiveIncome(player, data)
	DataService.CreatePetInstance(player, uid, pet)

	local disc = ensureFolder(player, "DiscoveredPets")
	local isNew = data.DiscoveredPets[petId] ~= true
	if isNew then
		data.DiscoveredPets[petId] = true
		ensureBoolValue(disc, petId, true)
	end
	DataService.RecordMutation(player, pet)

	DataService.SyncAttributes(player)
	for _, cb in ipairs(DataService.Callbacks.OnPetAdded) do
		task.spawn(cb, player, pet, isNew)
	end
	return pet, isNew
end

-- A bulk sale updates the income reference, hotbar and attributes once.
function DataService.RemovePets(player, uids)
	local data = DataService.Get(player)
	if not data then return 0 end
	local inv = player:FindFirstChild("PetInventory")
	local removed = 0
	for _, uid in ipairs(uids) do
		if data.Pets[uid] then
			data.Pets[uid], data.PlacedPets[uid] = nil, nil
			local sv = inv and inv:FindFirstChild(uid)
			if sv then sv:Destroy() end
			removed += 1
		end
	end
	if removed > 0 then
		local kept = {}
		for uid in string.gmatch(data.Hotbar or "", "[^,]+") do
			if data.Pets[uid] or (uid == "@pickaxe" and data.VoidResearch.Pickaxe) then table.insert(kept, uid) end
		end
		data.Hotbar = table.concat(kept, ",")
		refreshExclusiveIncome(player, data)
		DataService.SyncAttributes(player)
	end
	return removed
end

function DataService.RemovePet(player, uid)
	return DataService.RemovePets(player, { uid }) == 1
end

function DataService.AddMoney(player, amount)
	local data = DataService.Profiles[player]
	if not data then return 0 end
	amount = tonumber(amount) or 0
	if amount <= 0 or amount ~= amount then return data.Money end
	data.Money = math.min(1e300, data.Money + amount)
	player:SetAttribute("Money", data.Money)
	DataService.SyncLeaderstats(player)
	for _, cb in ipairs(DataService.Callbacks.OnMoneyChanged) do
		task.spawn(cb, player, data.Money)
	end
	return data.Money
end

function DataService.SpendMoney(player, amount)
	local data = DataService.Profiles[player]
	if not data then return false end
	amount = tonumber(amount) or 0
	if amount < 0 or amount ~= amount then return false end
	if data.Money < amount then return false end
	data.Money = math.max(0, data.Money - amount)
	player:SetAttribute("Money", data.Money)
	DataService.SyncLeaderstats(player)
	for _, cb in ipairs(DataService.Callbacks.OnMoneyChanged) do
		task.spawn(cb, player, data.Money)
	end
	return true
end

function DataService.UnlockWorldCheck(player)
	local data = DataService.Profiles[player]
	if not data then return end
	local changed = false
	for _, zone in ipairs(ZoneConfig.Zones) do
		if not data.UnlockedWorlds[zone.Id] and PetConfig.WorldHasRealPets(zone.Id) then
			if data.Power >= EconomyConfig.WorldUnlockPower(zone.Id) then
				data.UnlockedWorlds[zone.Id] = true
				changed = true
				for _, cb in ipairs(DataService.Callbacks.OnWorldUnlocked) do
					task.spawn(cb, player, zone.Id)
				end
			end
		end
	end
	if changed then
		DataService.SyncAttributes(player)
	end
end

function DataService.AddPower(player, amount)
	local data = DataService.Profiles[player]
	if not data then return 0 end
	amount = tonumber(amount) or 0
	if amount <= 0 or amount ~= amount then return data.Power end
	data.Power = math.min(1e300, data.Power + amount)
	player:SetAttribute("Power", data.Power)
	DataService.UnlockWorldCheck(player)
	DataService.SyncLeaderstats(player)
	for _, cb in ipairs(DataService.Callbacks.OnPowerChanged) do
		task.spawn(cb, player, data.Power)
	end
	return data.Power
end

function DataService.AddXP(player, amount)
	local data = DataService.Profiles[player]
	if not data then return end
	amount = tonumber(amount) or 0
	if amount <= 0 then return end
	data.XP += amount * DataService.EventBoosts.XP
	local leveled = false
	while data.XP >= EconomyConfig.XPToNext(data.Level) do
		data.XP -= EconomyConfig.XPToNext(data.Level)
		data.Level += 1
		leveled = true
	end
	player:SetAttribute("Level", data.Level)
	player:SetAttribute("XP", data.XP)
	player:SetAttribute("XPNext", EconomyConfig.XPToNext(data.Level))
	return leveled
end

function DataService.HasSpear(player, spearId)
	local data = DataService.Profiles[player]
	return data ~= nil and data.OwnedSpears[spearId] == true
end

function DataService.GrantSpear(player, spearId)
	local data = DataService.Profiles[player]
	if not data then return false end
	if not SpearCatalog.Get(spearId) then return false end
	data.OwnedSpears[spearId] = true
	local ownedFolder = ensureFolder(player, "OwnedSpears")
	ensureBoolValue(ownedFolder, spearId, true)
	DataService.SyncAttributes(player)
	return true
end

function DataService.AddBoost(player, boostName, seconds)
	local data = DataService.Profiles[player]
	if not data then return end
	if data.Boosts[boostName] == nil then return end
	local current = tonumber(data.Boosts[boostName]) or 0
	data.Boosts[boostName] = math.max(current, math.min(86400, current + (tonumber(seconds) or 0)))
	DataService.SyncAttributes(player)
end

-- Upgrade an older saved profile in-place. Called on load with the schema
-- version found in the save. Extend this when SCHEMA_VERSION changes.
local function validTarget(data, value)
	return type(value) == "number" and value % 1 == 0
		and (value == 0 or ThrowTargeting.IsValidTarget(data.Power, value))
end

local function volume(value)
	if type(value) == "number" and math.abs(value) < math.huge then
		return math.clamp(value, 0, 1)
	end
	return nil
end

local function migrateProfile(data, fromVersion)
	if type(data.AchState) ~= "table" or type(data.AchState.a) ~= "table" then
		data.AchState = defaultAchState()
	end
	-- v2 -> v3. Old toggles were saved as numbers. In Luau even 0 is truthy.
	local settings = data.Settings
	for key, default in pairs(settingDefaults) do
		local value = settings[key]
		if type(default) == "boolean" and type(value) ~= "boolean" then
			settings[key] = if value == 0 or value == 1 then value == 1 else default
		end
	end
	settings.MusicVolume = volume(settings.MusicVolume) or 1
	settings.SfxVolume = volume(settings.SfxVolume) or 1
	if not validTarget(data, settings.ThrowTarget) then settings.ThrowTarget = 0 end
	if settings.TitleLook ~= "Classic" then settings.TitleLook = "Throne" end
	if not table.find({ "M", "D", "MD", "DM" }, settings.PerfAuto) then settings.PerfAuto = "" end
	-- v4 -> v5. Keep sealed TEST 13 species unchanged. The new research
	-- counters and sets are independent of normal world unlocks.
	local research = data.VoidResearch
	if type(research) ~= "table" then
		research = {}
		data.VoidResearch = research
	end
	for _, key in { "Notes", "Crystals", "DragonMilestones" } do
		if type(research[key]) ~= "table" then research[key] = {} end
	end
	for _, key in { "Wins", "Eggs", "Hunts", "Pearls", "LastDragon", "Starhearts" } do
		local n = research[key]
		if type(n) ~= "number" or n < 0 or n % 1 ~= 0 then research[key] = 0 end
	end
	-- v5 -> v6. Keep TEST 14 eggs, notes and partial hunts. A charged
	-- three-crystal run already awarded its egg under the old rules.
	if fromVersion < 6 and research.Ready == true then research.Crystals = {} end
	research.Ready = nil
	research.Pickaxe = research.Pickaxe == true
	research.Rewarded = research.Rewarded == true
	-- v6 -> v7. Unclaimed cash and one-time dragon milestones survive rejoin.
	if type(data.OfflineBank) ~= "number" or not (data.OfflineBank >= 0 and data.OfflineBank <= 1e300) then
		data.OfflineBank = 0
	end
	-- v7 -> v8. Retire pearls without discarding partial credit. Only increase
	-- existing companions, keeping their rolled modifiers and Starheart.
	if fromVersion < 8 then
		research.Starhearts += math.ceil(research.Pearls / 12)
		for _, pet in pairs(data.Pets or {}) do
			local spec = type(pet) == "table" and PetConfig.Get(pet.PetId)
			if spec and spec.WorldId == "VoidedForest" and spec.Goal then
				local updated = MutationConfig.Apply(spec.Income, pet.Size or "Normal", pet.Visual or "Normal")
				pet.Income = math.max(tonumber(pet.Income) or 0, updated * (if pet.Starheart then 1.5 else 1))
			end
		end
	end
	research.Pearls = nil
	-- v9 -> v10. Growth belongs to a UID, independent of hatch size and income.
	local function bounded(value, lo, hi)
		return if type(value) == "number" and value % 1 == 0 then math.clamp(value, lo, hi) else lo
	end
	local old = if type(data.Farm) == "table" then data.Farm else {}
	local fruit, left = {}, 200
	if type(old.Fruit) == "table" then
		for i = 1, 29 do
			local key = tostring(i)
			local n = bounded(old.Fruit[key], 0, left)
			if n > 0 then fruit[key], left = n, left - n end
		end
	end
	-- v10 -> v11. Completed harvest gates count towards grove mastery.
	-- A giant count is a subset of Fruit, never extra inventory space.
	local farm = FarmConfig
	local giant, harvests = {}, {}
	local previous = bounded(old.Zone, 1, 29)
	for i=1,29 do
		local key = tostring(i)
		local n = bounded(type(old.Giant)=="table" and old.Giant[key], 0, fruit[key] or 0)
		if n>0 then giant[key] = n end
		local count = bounded(type(old.Harvests)=="table" and old.Harvests[key],0,1e9)
		if fromVersion<11 then
			if i<previous then count=farm.Need(i)
			elseif i==previous then count=bounded(old.Progress,0,farm.Need(i)) end
		end
		if count>0 then harvests[key]=count end
	end
	local basket = if type(old.Basket)=="table" then old.Basket else {}
	local today=math.floor(os.time()/86400)
	local zone = farm.Unlocked(data.Power)
	data.Farm = {Zone=zone, Progress=math.min(harvests[tostring(zone)] or 0,farm.Need(zone)), Fruit=fruit,
		Basket={Day=today,Mask=if basket.Day==today then bounded(basket.Mask,0,2^29-1) else 0},
		Giant=giant, Harvests=harvests, Blooms=bounded(old.Blooms,0,1e9), Dry=bounded(old.Dry,0,farm.BloomGuarantee-1)}
	-- v12 changes the curve to linear. Convert the old size back to XP
	-- just once, rounding up so no existing animal shrinks.
	data.Farm.Times = {}
	if type(old.Times)=="table" then
		for i in farm.Crops do
			local key=tostring(i)
			local time=bounded(old.Times[key],0,86400000)
			if time>0 then data.Farm.Times[key]=time end
		end
	end
	data.Farm.Shell = if farm.CanWear(data.Farm,old.Shell) then old.Shell else ""
	if fromVersion<11 then
		for _, pet in pairs(data.Pets) do
			local spec = type(pet)=="table" and PetConfig.Get(pet.PetId)
			if spec and spec.WorldId=="Winter" then
				local updated=MutationConfig.Apply(PetConfig.GetMoneyPerSecond(spec),pet.Size,pet.Visual)
				pet.Income=math.max(tonumber(pet.Income) or 0,updated*(if pet.Starheart then 1.5 else 1))
			end
		end
	end
	for _, pet in pairs(data.Pets) do
		if type(pet) == "table" and pet.GrowthXP ~= nil then
			pet.GrowthXP = bounded(pet.GrowthXP, 0, farm.MaxXP)
			if fromVersion<12 then pet.GrowthXP=math.ceil(math.sqrt(pet.GrowthXP*farm.MaxXP)) end
		end
	end
	-- v3 -> v4. A missing queue starts empty via the default merge.
	-- Never replace an existing queue, including on an older profile.
	if fromVersion >= SCHEMA_VERSION then
		return
	end
	-- v1 -> v2: ProcessedPurchases introduced (idempotent receipts); the
	-- default merge already provides an empty set for older saves.
	data.ProcessedPurchases = data.ProcessedPurchases or {}
	-- v8 -> v9. Older servers cannot resolve seasonal IDs. Keep saved
	-- IDs verbatim, including sealed biome pets purchased before TEST 22.
	data._schema = SCHEMA_VERSION
end

-- Acquire the cross-server session lock for a player. Returns true when this
-- server owns the session. Retries until SESSION_ACQUIRE_TIMEOUT_SECONDS so
-- a player hopping servers right after leaving waits for the previous
-- server to save + release instead of loading stale data (dupe window).
local function acquireSession(player, meta)
	if DataService.IsStudio or not DataService.SessionStore then
		return true
	end
	if not SESSION_LOCK_ENABLED then
		return true
	end
	local key = tostring(player.UserId)
	local deadline = os.clock() + SESSION_ACQUIRE_TIMEOUT_SECONDS
	while os.clock() < deadline and DataService.Meta[player] == meta and not meta.closing do
		-- UpdateAsync may retry the callback or fail after calling it.
		-- Trust only the final committed result.
		local ok, lock = pcall(function()
			return DataService.SessionStore:UpdateAsync(key, function(current)
				local now = os.time()
				if
					type(current) ~= "table"
					or (tonumber(current.ts) or 0) < now - SESSION_STALE_SECONDS
					or current.job == meta.token
				then
					return { job = meta.token, ts = now }
				end
				return nil -- locked by another live server; abort update
			end)
		end)
		if ok and type(lock) == "table" and lock.job == meta.token then
			return true
		end
		task.wait(if ok then 2 else 1)
	end
	return false
end

local function releaseSession(player, meta)
	if DataService.IsStudio or not DataService.SessionStore then
		return
	end
	if not SESSION_LOCK_ENABLED then
		return
	end
	local key = tostring(player.UserId)
	pcall(function()
		DataService.SessionStore:UpdateAsync(key, function(current)
			if type(current) == "table" and current.job == meta.token then
				-- nil cancels UpdateAsync. Write an expired marker instead.
				return { job = "", ts = 0 }
			end
			return nil
		end)
	end)
end

local function heartbeatSession(player)
	local meta = DataService.Meta[player]
	if not meta or meta.released or not meta.loadedOK then return false end
	if DataService.IsStudio or not SESSION_LOCK_ENABLED then return true end
	if not DataService.SessionStore then return false end
	local key = tostring(player.UserId)
	local ok, lock = pcall(function()
		return DataService.SessionStore:UpdateAsync(key, function(current)
			if type(current) == "table" and current.job == meta.token then
				return { job = meta.token, ts = os.time() }
			end
			return nil
		end)
	end)
	return ok and type(lock) == "table" and lock.job == meta.token
end

-- Verify gamepass ownership server-side and mirror it into
-- data.OwnedPasses. Previously passes were never verified in production
-- (paying players received nothing) while pass-gated settings could be
-- toggled freely. Pass IDs come from Shared/ProductCatalog + VipConfig;
-- after the Stilledev migration those IDs must point at Stilledev's own
-- passes (see docs/PUBLISHING.md). IDs <= 0 are skipped.
local function syncPasses(player, data)
	if DataService.IsStudio then
		return
	end
	local passIds = ProductCatalog.PassIds or {}
	local passMap = {
		["2xMoney"] = passIds.x2Cash,
		["2xPower"] = passIds.x2Power,
		["2xLuck"] = passIds.x2Luck,
		["AutoSkip"] = ProductCatalog.AutoSkipPassId,
		["VIP"] = VipConfig.PassId,
		["2xTrainSpeed"] = ProductCatalog.SpeedPassId,
	}
	if (tonumber(ProductCatalog.AutoTrainPassId) or 0) > 0 then
		passMap["AutoTrain"] = ProductCatalog.AutoTrainPassId
	end
	for key, passId in pairs(passMap) do
		if type(passId) == "number" and passId > 0 then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
			end)
			if ok then
				data.OwnedPasses[key] = owns == true
			end
		end
	end
end

-- Never replicate an amount that can be chosen by the client. A pending
-- balance belongs to the saved profile, its one-use token to this session.
local function prepareOffline(player, data, meta)
	local last = tonumber(data.LastLeaveAt) or 0
	local away = if last > 0 then math.max(0, os.time() - last) else 0
	local reward, eligible = Offline.Reward(DataService.ComputeMoneyPerSecond(player, true), away)
	data.OfflineBank = math.min(1e300, data.OfflineBank + reward)
	data.LastLeaveAt = os.time()
	if data.OfflineBank > 0 then
		meta.offline = { id = HttpService:GenerateGUID(false), amount = data.OfflineBank,
			away = away, eligible = eligible, saved = data.OfflineBank > reward }
	end
	player:SetAttribute("OfflinePending", meta.offline and meta.offline.id)
end

function DataService.Load(player)
	local data = createDefaultData()
	local meta = {
		loadedOK = DataService.IsStudio, poisoned = false, loading = true,
		token = SERVER_JOB_ID .. "/" .. HttpService:GenerateGUID(false),
	}
	DataService.Meta[player] = meta
	if not DataService.IsStudio and DataService.Store then
		if not acquireSession(player, meta) then
			if DataService.Meta[player] ~= meta or meta.closing then return nil end
			-- Another server owns this profile (or the session store is
			-- unreachable). Do NOT load or save anything: kick so the
			-- player retries once the owning server releases the lock.
			meta.poisoned = true
			meta.loadedOK = false
			DataService.Profiles[player] = data
			warn("[DataService] Session locked by another server for", player.Name, "(UserId", player.UserId .. ")")
			player:Kick("Your data is still saving from your last server. Please wait a moment and rejoin.")
			return data
		end

		-- A disconnect can occur during any yielding Roblox call. Never republish
		-- a detached profile or release a newer connection's session.
		local function departed()
			if DataService.Meta[player] == meta and not meta.closing then return false end
			releaseSession(player, meta)
			return true
		end
		if departed() then return nil end
		local saved, loadOK
		for attempt = 1, LOAD_MAX_ATTEMPTS do
			loadOK, saved = pcall(function()
				return DataService.Store:GetAsync(tostring(player.UserId))
			end)
			if departed() then return nil end
			if loadOK then
				break
			end
			warn("[DataService] Load attempt", attempt, "failed for", player.Name)
			task.wait(attempt * 0.5)
		end

		if departed() then return nil end
		local invalid = saved ~= nil and type(saved) ~= "table"
		if type(saved) == "table" then
			invalid = (tonumber(saved._schema) or 1) > SCHEMA_VERSION
			for key, default in pairs(data) do
				if type(default) == "table" and saved[key] ~= nil and type(saved[key]) ~= "table"
					and key ~= "Settings" and key ~= "Boosts" and key ~= "AchState" then invalid = true end
			end
			for _, key in { "Power", "Money" } do
				local n = saved[key]
				if n ~= nil and (type(n) ~= "number" or n ~= n or math.abs(n) == math.huge) then invalid = true end
			end
		end
		if not loadOK or invalid then
			-- CRITICAL: never fall through with default data on a failed
			-- load. Saving defaults would WIPE the player's real progress.
			meta.poisoned = true
			meta.loadedOK = false
			DataService.Profiles[player] = data
			releaseSession(player, meta)
			warn("[DataService] Load failed for", player.Name, "- kicking without saving. Progress is safe.")
			player:Kick("We couldn't load your data. Please rejoin - your progress is safe.")
			return data
		end

		meta.loadedOK = true
		if type(saved) == "table" then
			local fromVersion = tonumber(saved._schema) or 1
			local defaultSettings, defaultBoosts = data.Settings, data.Boosts
			for k, v in pairs(saved) do
				-- These optional daily tables have nil defaults, hence no keys.
				if data[k] ~= nil or ((k == "Quests" or k == "HunterGuild") and type(v) == "table") then
					data[k] = v
				end
			end
			-- Deep-merge nested preference tables so options added in
			-- newer versions still appear for older saves.
			if type(data.Settings) ~= "table" then
				data.Settings = defaultSettings
			end
			for k, v in pairs(defaultSettings) do
				if data.Settings[k] == nil then
					data.Settings[k] = v
				end
			end
			if type(data.Boosts) ~= "table" then
				data.Boosts = defaultBoosts
			end
			for k, v in pairs(defaultBoosts) do
				if data.Boosts[k] == nil then
					data.Boosts[k] = v
				end
			end
			migrateProfile(data, fromVersion)
		end
	end
	syncPasses(player, data)
	if DataService.Meta[player] ~= meta or meta.closing then
		releaseSession(player, meta)
		return nil
	end
	meta.loading = false
	DataService.Profiles[player] = data
	if not DataService.IsStudio then
		if not data.OwnedPasses.AutoTrain then data.Settings.AutoTrainOn = false end
		if not data.OwnedPasses.AutoSkip then data.Settings.AutoSkipOn = false end
	end
	local equipped = SpearCatalog.Get(data.EquippedSpearId)
	if equipped and equipped.Source == "Owner" and not OwnerAuth.IsOwner(player) then
		data.EquippedSpearId = SpearCatalog.Economy.StarterSpearId
	end

	local ls = ensureFolder(player, "leaderstats")
	ensureStringValue(ls, "Money", "0")
	ensureStringValue(ls, "Throw Power", "0")
	ensureStringValue(ls, "Money/s", "0")

	local ownedFolder = ensureFolder(player, "OwnedSpears")
	for spearId, ok in pairs(data.OwnedSpears) do
		if ok then ensureBoolValue(ownedFolder, spearId, true) end
	end

	local disc = ensureFolder(player, "DiscoveredPets")
	for pid, ok in pairs(data.DiscoveredPets) do
		if ok then ensureBoolValue(disc, pid, true) end
	end

	local mutFolder = ensureFolder(player, "MutationIndex")
	for mk, ok in pairs(data.MutationIndex) do
		if ok then ensureBoolValue(mutFolder, mk, true) end
	end

	refreshExclusiveIncome(player, data)
	prepareOffline(player, data, meta)
	ensureFolder(player, "PetInventory")
	for uid, pet in pairs(data.Pets) do
		DataService.CreatePetInstance(player, uid, pet)
	end

	player:SetAttribute("ThrowTarget", data.Settings.ThrowTarget)
	player:SetAttribute("ThrowWorld", 0)
	player:SetAttribute("ThrowMode", "idle")
	player:SetAttribute("IsThrowing", false)
	player:SetAttribute("IsTraining", false)
	player:SetAttribute("InThrowCinematic", false)
	player:SetAttribute("ThrowMeterActive", false)
	player:SetAttribute("SpearHandlingState", "Held")
	player:SetAttribute("CarriedPetUid", "")
	player:SetAttribute("GlobalRankState", "ok")
	player:SetAttribute("GlobalRank", 0)
	player:SetAttribute("GlobalRankExact", false)
	player:SetAttribute("FriendBoostCount", 0)
	player:SetAttribute("SightDue", "123")
	player:SetAttribute("CrossingDataWait", 0.5)
	player:SetAttribute("KeepChecked", true)

	DataService.SyncAttributes(player)
	return data
end

function DataService.Save(player): boolean
	local data = DataService.Profiles[player]
	local meta = DataService.Meta[player]
	if not data or not meta or not meta.loadedOK or meta.poisoned then
		warn("[DataService] Refusing to save unloaded profile for", player.Name)
		return false
	end
	if DataService.IsStudio or not DataService.Store then return false end
	-- Serialize save requests for this profile, including autosaves and purchases.
	while meta.saving do task.wait(0.1) end
	if DataService.Meta[player] ~= meta or meta.released or meta.loading then return false end
	meta.saving = true
	data.LastLeaveAt = os.time()
	for attempt = 1, SAVE_MAX_ATTEMPTS do
		-- Refresh ownership before writing. A stale server must not blindly save.
		if heartbeatSession(player) then
			local ok = pcall(function()
				DataService.Store:SetAsync(tostring(player.UserId), data)
			end)
			if ok then
				player:SetAttribute("SaveWarning", false)
				meta.saving = false
				return true
			end
		end
		warn("[DataService] Save attempt", attempt, "failed for", player.Name)
		if attempt < SAVE_MAX_ATTEMPTS then task.wait(attempt * 0.5) end
	end
	meta.saving = false
	player:SetAttribute("SaveWarning", true)
	warn("[DataService] SAVE FAILED for", player.Name, "- progress since last save may be lost")
	return false
end

local function finishSession(player)
	local meta = DataService.Meta[player]
	if not meta then return end
	if meta.closing then
		while not meta.finished do task.wait(0.1) end
		return
	end
	-- Resolve an earned hatch before the final snapshot. No new user actions
	-- can interleave here: the callback performs only synchronous grants.
	if not meta.loading and not meta.poisoned and DataService.SettleThrow then
		local ok, err = pcall(DataService.SettleThrow, player)
		if not ok then warn("[DataService] final hatch", err) end
	end
	meta.closing = true
	if not meta.loading and DataService.Save(player) then
		meta.released = true
		releaseSession(player, meta)
	end
	meta.finished = true
end

function DataService.Init(achievements)
	DataService.Achievements = achievements
	local setSetting = Remotes:FindFirstChild("SetSetting")
	if setSetting and setSetting:IsA("RemoteEvent") then
		setSetting.OnServerEvent:Connect(function(player, key, value)
			if not DataService.Allow(player, "setSetting", 25, 60) then return end
			local data = DataService.Profiles[player]
			if not data or type(key) ~= "string" then return end
			-- SECURITY: accept only the keys and value types used by the controls.
			-- In particular, never accept the stored AutoTrainOn / AutoSkipOn aliases.
			local settings = data.Settings
			if key == "Music" or key == "Sound" or key == "MusicVolume" or key == "SfxVolume" then
				if key == "Music" then key = "MusicVolume" end
				if key == "Sound" then key = "SfxVolume" end
				value = volume(value)
				if value == nil then return end
			elseif key == "ThrowTarget" then
				if not validTarget(data, value) then return end
			elseif key == "PerfAuto" then
				if settings.PerfSet or (value ~= 0.5 and value ~= 1) then return end
				local device = if value == 0.5 then "M" else "D"
				if string.find(settings.PerfAuto, device, 1, true) then return end
				value = settings.PerfAuto .. device
			else
				if type(value) ~= "boolean" and value ~= 0 and value ~= 1 then return end
				value = value == true or value == 1
				if key == "AutoTrain" or key == "AutoSkip" then
					if not DataService.IsStudio and data.OwnedPasses[key] ~= true then return end
					key ..= "On"
				elseif key == "PerformanceMode" then
					settings.PerfSet = true
					player:SetAttribute("PerfSet", true)
				elseif not table.find({
					"ShowMyPets", "ShowOtherPets", "FullCreatureSize", "CreatureGifts", "AutoSkipKeepRare",
					"SpearAutoEquipped", "PadVibration", "QHKeep_Divine", "QHKeep_Secret", "QHKeep_Titan", "QHKeep_Universe",
				}, key) then
					return
				end
			end
			settings[key] = value
			player:SetAttribute(key, value)
		end)
	end

	local updateLogSeen = Remotes:FindFirstChild("UpdateLogSeen")
	if updateLogSeen and updateLogSeen:IsA("RemoteEvent") then
		updateLogSeen.OnServerEvent:Connect(function(player)
			if not DataService.Allow(player, "updateLogSeen", 6, 16) then return end
			local data = DataService.Profiles[player]
			if not data then return end
			local cfg = require(Shared:WaitForChild("UpdateLogConfig"))
			data.UpdateLogSeen = cfg.Version or 8
			player:SetAttribute("UpdateLogSeen", data.UpdateLogSeen)
		end)
	end

	local comingSoon = Remotes:FindFirstChild("ComingSoon")
	if comingSoon and comingSoon:IsA("RemoteEvent") then
		comingSoon.OnServerEvent:Connect(function() end)
	end

	local giveCurrency = Remotes:FindFirstChild("GiveCurrency")
	if giveCurrency and giveCurrency:IsA("RemoteEvent") then
		giveCurrency.OnServerEvent:Connect(function(player, amount)
			if not DataService.IsStudio then return end
			DataService.AddMoney(player, tonumber(amount) or 0)
		end)
	end

	local setPlayerPower = Remotes:FindFirstChild("SetPlayerPower")
	if setPlayerPower and setPlayerPower:IsA("RemoteEvent") then
		setPlayerPower.OnServerEvent:Connect(function(player, value)
			if not DataService.IsStudio then return end
			local data = DataService.Profiles[player]
			if not data then return end
			data.Power = math.max(0, tonumber(value) or 0)
			player:SetAttribute("Power", data.Power)
			DataService.UnlockWorldCheck(player)
			DataService.SyncLeaderstats(player)
		end)
	end

	local function updateFriends()
		local players = Players:GetPlayers()
		for _, p in ipairs(players) do
			local count = 0
			for _, other in ipairs(players) do
				if other ~= p then
					local ok, isFriend = pcall(p.IsFriendsWith, p, other.UserId)
					if ok and isFriend then
						count += 1
					end
				end
			end
			p:SetAttribute("FriendBoostCount", count)
		end
	end

	Players.PlayerAdded:Connect(function()
		task.defer(updateFriends)
	end)
	Players.PlayerRemoving:Connect(function(player)
		finishSession(player)
		DataService.Profiles[player] = nil
		DataService.Meta[player] = nil
		task.defer(updateFriends)
	end)

	game:BindToClose(function()
		if DataService.IsStudio then return end
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(finishSession, player)
		end
		for player, _ in pairs(DataService.Meta) do
			finishSession(player)
		end
	end)

	task.spawn(function()
		local nextAutosaveAt = os.clock() + AUTOSAVE_INTERVAL_SECONDS
		local nextHeartbeatAt = os.clock() + SESSION_HEARTBEAT_SECONDS
		while true do
			task.wait(1)
			-- Periodic autosave: a server crash previously rolled every
			-- player back to their join-time state.
			local nowClock = os.clock()
			if nowClock >= nextAutosaveAt then
				nextAutosaveAt = nowClock + AUTOSAVE_INTERVAL_SECONDS
				for _, player in ipairs(Players:GetPlayers()) do
					task.spawn(DataService.Save, player)
				end
			end
			if SESSION_LOCK_ENABLED and nowClock >= nextHeartbeatAt then
				nextHeartbeatAt = nowClock + SESSION_HEARTBEAT_SECONDS
				for _, player in ipairs(Players:GetPlayers()) do
					task.spawn(heartbeatSession, player)
				end
			end
			for _, player in ipairs(Players:GetPlayers()) do
				local data = DataService.Get(player)
				if data then
					data.PlaytimeSeconds = (data.PlaytimeSeconds or 0) + 1
					local mps = DataService.ComputeMoneyPerSecond(player)
					if mps > 0 then
						data.Money = math.min(1e300, data.Money + mps)
						player:SetAttribute("Money", data.Money)
					end
					local expired = false
					for bName, left in pairs(data.Boosts) do
						if left > 0 then
							data.Boosts[bName] = math.max(0, left - 1)
							if data.Boosts[bName] == 0 then expired = true end
							player:SetAttribute("Boost" .. bName .. "Left", data.Boosts[bName])
						end
					end
					if expired or data.PlaytimeSeconds % 3600 == 0 then
						DataService.SyncAttributes(player)
					else
						player:SetAttribute("MoneyPerSecond", mps)
						DataService.SyncLeaderstats(player)
					end
				end
			end
		end
	end)
end

return DataService
