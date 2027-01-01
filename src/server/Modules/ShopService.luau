local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SpearCatalog = require(Shared:WaitForChild("SpearCatalog"))
local IndexConfig = require(Shared:WaitForChild("IndexConfig"))
local PetConfig = require(Shared:WaitForChild("PetConfig"))
local MutationConfig = require(Shared:WaitForChild("MutationConfig"))
local VoidSpearConfig = require(Shared:WaitForChild("VoidSpearConfig"))
local LuckySpinConfig = require(Shared:WaitForChild("LuckySpinConfig"))
local ProductCatalog = require(Shared:WaitForChild("ProductCatalog"))

local OwnerAuth = require(script.Parent:WaitForChild("OwnerAuth"))
local DataService = require(script.Parent:WaitForChild("DataService"))

local ShopService = {}
local shopConfig = require(Shared:WaitForChild("RobuxShopConfig"))
local purchaseResult = Remotes:FindFirstChild("PurchaseResult")
local simulations = setmetatable({}, { __mode = "k" })

local Codes = {
	REALM = {
		{ Kind = "VoidCharge", Count = 2 },
		{ Kind = "Boost", Boost = "Luck", Seconds = 900 },
		{ Kind = "Boost", Boost = "Power", Seconds = 900 },
	},
	UPDATE6 = {
		{ Kind = "VoidCharge", Count = 1 },
		{ Kind = "Spins", Count = 2 },
		{ Kind = "Boost", Boost = "Money", Seconds = 900 },
	},
	["UPDATE6.5"] = {
		{ Kind = "VoidCharge", Count = 1 },
		{ Kind = "Boost", Boost = "Luck", Seconds = 900 },
		{ Kind = "Boost", Boost = "Money", Seconds = 900 },
	},
	SPEAR = {
		{ Kind = "Boost", Boost = "Luck", Seconds = 600 },
		{ Kind = "Spins", Count = 1 },
	},
	RELEASE = {
		{ Kind = "Boost", Boost = "Money", Seconds = 600 },
		{ Kind = "Boost", Boost = "Power", Seconds = 600 },
	},
}

local function grantItems(player, items)
	local data = DataService.Get(player)
	if not data then return end
	for _, item in ipairs(items) do
		if item.Kind == "VoidCharge" then
			data.LuckCharges = (data.LuckCharges or 0) + (tonumber(item.Count) or 1)
		elseif item.Kind == "Spins" then
			data.SpinTickets = (data.SpinTickets or 0) + (tonumber(item.Count) or 1)
		elseif item.Kind == "Boost" and item.Boost then
			DataService.AddBoost(player, item.Boost, tonumber(item.Seconds) or 600)
		elseif item.Kind == "Money" then
			DataService.AddMoney(player, tonumber(item.Amount) or 0)
		elseif item.Kind == "Spear" and item.SpearId then
			DataService.GrantSpear(player, item.SpearId)
		end
	end
	DataService.SyncAttributes(player)
end

local function buyBestSpear(player)
	local data = DataService.Get(player)
	if not data then return { ok = false, reason = "no_data" } end
	local best = nil
	for _, sp in ipairs(SpearCatalog.List or {}) do
		if not data.OwnedSpears[sp.Id] and sp.Price and sp.Price >= 0 and sp.Price <= data.Money
			and not sp.Limited and not sp.Exclusive and not sp.Retired and sp.Source ~= "Owner" then
			if not best or (sp.Luck or 1) > (best.Luck or 1) then
				best = sp
			end
		end
	end
	if not best then
		return { ok = false, reason = "money" }
	end
	if not DataService.SpendMoney(player, best.Price) then return { ok = false, reason = "money" } end
	DataService.GrantSpear(player, best.Id)
	data.EquippedSpearId = best.Id
	if data.TutorialStep == 6 then
		data.TutorialStep = 7
		player:SetAttribute("TutorialStep", 7)
	end
	DataService.SyncAttributes(player)
	return { ok = true, spearId = best.Id, equipped = best.Id }
end

-- Only these existing passes deliver the advertised benefits server-side.
-- SECURITY: no caller-supplied price, Roblox ID, receipt or ownership flag.
local passFields = { x2Cash = "2xMoney", x2Power = "2xPower", AutoSkip = "AutoSkip", AutoTrain = "AutoTrain" }
local attempts = setmetatable({}, { __mode = "k" })

local function activeProfile(player, data)
	local meta = DataService.Meta[player]
	return data ~= nil and data == DataService.Get(player) and meta and meta.loadedOK and not meta.poisoned and not meta.closing
end

local function verifyPass(player, data, item)
	local ok, owned = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, item.Id)
	if not ok or not activeProfile(player, data) then return nil end
	if owned == true then
		data.OwnedPasses[passFields[item.Key]] = true
		DataService.SyncAttributes(player)
	end
	return owned
end

local supported = ProductCatalog.Supported

-- Santa eggs are the only paid random item allowed through this flow.
-- Access to the normal shop never implies access to paid random items.
local policyCache = setmetatable({}, { __mode = "k" })
local function santaAllowed(player, data)
	if not activeProfile(player, data) then return false end
	if DataService.IsStudio then return true end -- synthetic prompts only
	local cached = policyCache[player]
	if cached and cached.expires > os.clock() then return cached.allowed end
	local ok, info = pcall(function()
		return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
	end)
	if not activeProfile(player, data) then return false end
	local allowed = ok and type(info) == "table" and info.ArePaidRandomItemsRestricted == false
	policyCache[player] = { allowed = allowed, expires = os.clock() + (if allowed then 60 else 10) }
	return allowed
end

local function fulfillable(item)
	return supported(item) or (item ~= nil and item.Kind == "SantaEgg")
end

local function openSanta(player, data)
	if not santaAllowed(player, data) then return { ok = false, reason = "Unavailable" } end
	-- A delivery that has not made it to the store cannot be opened yet.
	for _, pending in DataService.Meta[player].pendingReceipts or {} do
		if type(pending) == "table" and pending.item.Kind == "SantaEgg" then
			return { ok = false, reason = "Saving purchase" }
		end
	end
	local queue = data.SantaEggs
	local sealed = queue[#queue]
	if not sealed then return { ok = false, reason = "No eggs" } end
	-- SECURITY: an unknown sealed ID stays in the queue. Never reroll it.
	local id = ProductCatalog.SantaReward(if type(sealed) == "table" then sealed.Id else sealed)
	if not id then return { ok = false, reason = "Unrecognised egg. Your egg is still saved." } end
	local size, visual = MutationConfig.Read(sealed)
	local config = PetConfig.Get(id)
	if not config or config.WorldId ~= "Winter" or ReplicatedStorage:GetAttribute("WinterReady") ~= true then
		return { ok = false, reason = "Winter pets are loading. Your egg is still saved." }
	end
	-- No yielding between removing a sealed result and granting its pet.
	table.remove(queue)
	local pet, first = DataService.AddPet(player, id, size, visual, { Locked = true, Fresh = true })
	if not pet then
		table.insert(queue, sealed)
		return { ok = false, reason = "Try again" }
	end
	return { ok = true, id = id, size = size, visual = visual, remaining = #queue, income = pet.Income, first = first == true }
end

local function packAmount(data, item)
	if item.Kind == "Cash" then return shopConfig.CashBase(data.Money) * item.Pct end
	if item.Kind == "Power" then return math.floor(shopConfig.PowerBase(data.Power) * item.Pct) end
	return nil
end

local function grantPack(player, item, amount)
	if item.Kind == "Cash" then
		DataService.AddMoney(player, amount)
	else
		DataService.AddPower(player, amount)
	end
end

-- SECURITY: grant the exact catalog pet only. The client never supplies a
-- bonus, instance ID, rarity, duration or item quantity.
local function grantExtra(player, data, item)
	if item.Kind == "SantaEgg" then
		-- Save every outcome together with the receipt, before revealing any
		-- of them. A reconnect cannot reroll, duplicate or split a pack.
		local sealed = {}
		local random = Random.new()
		for _ = 1, item.Count do
			local pet = ProductCatalog.SantaRoll(random:NextInteger(1, 1000))
			if not pet or not PetConfig.Get(pet.Id) then return false end
			-- Use the standard mutation roll at base luck. These probabilities
			-- match the pre-purchase odds regardless of delayed delivery.
			local size, visual = MutationConfig.Roll(random, 1)
			table.insert(sealed, { Id = pet.Id, S = size, V = visual })
		end
		for _, id in sealed do table.insert(data.SantaEggs, id) end
		return true
	elseif item.Kind == "Exclusive" then
		if not PetConfig.Get(item.PetId) then return false end
		local pet = DataService.AddPet(player, item.PetId, "Normal", "Normal", {
			Locked = true, Bonus = item.Bonus,
		})
		return pet ~= nil
	elseif item.Key == "TrainingPotion" then
		-- A confirmed purchase always gets all 15 minutes, even if a separate
		-- reward filled the timer while the purchase window was open.
		data.Boosts.Power = (tonumber(data.Boosts.Power) or 0) + item.Seconds
		DataService.SyncAttributes(player)
		return true
	end
	return false
end

local function present(player, id, item, amount)
	if item.Kind == "SantaEgg" then
		local data = DataService.Get(player)
		if data then player:SetAttribute("SantaEggs", #data.SantaEggs) end
	end
	if purchaseResult and player.Parent == Players then
		purchaseResult:FireClient(player, "Granted", { Id = id, Key = item.Key, Kind = item.Kind, R = { A = amount } })
	end
end

-- SECURITY: Product IDs must belong to this experience. Cache positive lookups for this server only.
local listed = {}
local function listedHere(id)
	if listed[id] then return true end
	local pages = MarketplaceService:GetDeveloperProductsAsync()
	while true do
		for _, product in ipairs(pages:GetCurrentPage()) do
			if product.ProductId == id then
				listed[id] = true
				return true
			end
		end
		if pages.IsFinished then return false end
		pages:AdvanceToNextPageAsync()
	end
end

local function requestPurchase(player, data, key)
	local unavailable = { ok = false, reason = "Coming soon" }
	local item = ProductCatalog.Get(key)
	if not fulfillable(item) or not activeProfile(player, data) then return unavailable end
	if item.Kind == "SantaEgg" then
		if not santaAllowed(player, data) then return { ok = false, reason = "Not available in your region" } end
		-- Only gate new prompts. Existing paid receipts and sealed eggs
		-- must still be honored during a partial asset deployment.
		if ReplicatedStorage:GetAttribute("WinterReady") ~= true then
			return { ok = false, reason = "Santa pets are loading" }
		end
		for _, pet in ProductCatalog.SantaPets do
			if not PetConfig.Get(pet.Id) then return unavailable end
		end
	end
	if item.Key == "TrainingPotion" and (tonumber(data.Boosts.Power) or 0) + item.Seconds > 86400 then
		return { ok = false, reason = "Potion time is full" }
	end
	if item.Kind == "Exclusive" and not PetConfig.Get(item.PetId) then return unavailable end
	if DataService.IsStudio then
		if not purchaseResult then return unavailable end
		if item.Pass and data.OwnedPasses[passFields[key]] then return { ok = false, reason = "Already owned" } end
		local token = game:GetService("HttpService"):GenerateGUID(false)
		simulations[player] = { token = token, item = item, expires = os.clock() + 120 }
		purchaseResult:FireClient(player, "SimPrompt", { Token = token, Robux = item.Robux, Name = item.Name })
		return { ok = true, simulated = true }
	end
	if not ProductCatalog.PaidEnabled or item.Id <= 0 then return unavailable end
	local now = os.clock()
	if attempts[player] and now - attempts[player] < 3 then return { ok = false, reason = "Slow down" } end
	attempts[player] = now
	local ok, info = pcall(function()
		if not item.Pass and not listedHere(item.Id) then return nil end
		return MarketplaceService:GetProductInfoAsync(item.Id, if item.Pass then Enum.InfoType.GamePass else Enum.InfoType.Product)
	end)
	if not ok or not info or info.IsForSale ~= true or type(info.PriceInRobux) ~= "number"
		or info.PriceInRobux <= 0 or info.PriceInRobux % 1 ~= 0 or not activeProfile(player, data) then
		return { ok = false, reason = "Price unavailable" }
	end
	if item.Pass then
		if not info.Creator or info.Creator.CreatorType == "Group"
			or (info.Creator.CreatorTargetId or info.Creator.Id) ~= game.CreatorId then return unavailable end
		local owned = verifyPass(player, data, item)
		if owned == true then return { ok = false, reason = "Already owned" } end
		if owned ~= false then return unavailable end
	elseif item.Kind == "Cash" or item.Kind == "Power" then
		local balance = if item.Kind == "Cash" then data.Money else data.Power
		if balance + packAmount(data, item) > 1e300 then return { ok = false, reason = "Balance limit" } end
	end
	local prompt = if item.Pass then MarketplaceService.PromptGamePassPurchase else MarketplaceService.PromptProductPurchase
	local prompted = pcall(prompt, MarketplaceService, player, item.Id)
	return if prompted then { ok = true, prompted = true } else unavailable
end

function ShopService.Init()
	if ProductCatalog.PaidEnabled then
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
			local item = ProductCatalog.ByPassId(id)
			if not purchased or not item or not passFields[item.Key] then return end
			local data = DataService.Get(player)
			-- Roblox ownership may lag the dialog. Never grant from a dialog alone.
			for attempt = 1, 4 do
				if not activeProfile(player, data) or data.OwnedPasses[passFields[item.Key]] then return end
				if verifyPass(player, data, item) then
					present(player, "pass:" .. item.Key, item)
					return
				end
				if attempt < 4 then task.wait(2 ^ (attempt - 1)) end
			end
			if purchaseResult and activeProfile(player, data) then
				purchaseResult:FireClient(player, "PendingPass", { Key = item.Key })
			end
		end)
	end
	local spearShop = Remotes:FindFirstChild("SpearShop")
	if spearShop and spearShop:IsA("RemoteFunction") then
		spearShop.OnServerInvoke = function(player, action, arg)
			if not DataService.Allow(player, "spearShop", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			local sp = SpearCatalog.Get(arg)
			if sp and sp.Source == "Owner" and not OwnerAuth.IsOwner(player) then
				return { ok = false, reason = "locked" }
			end
			if action == "Buy" then
				if not sp then return { ok = false, reason = "missing" } end
				if data.OwnedSpears[sp.Id] then
					data.EquippedSpearId = sp.Id
					DataService.SyncAttributes(player)
					return { ok = true, spearId = sp.Id, equipped = sp.Id }
				end
				-- SECURITY: reward spears have display price zero, but are never sold for cash.
				if sp.Limited or sp.Retired or sp.Exclusive or not table.find(SpearCatalog.List, sp) then
					return { ok = false, reason = "locked" }
				end
				local price = tonumber(sp.Price)
				if not price or price < 0 then
					return { ok = false, reason = "locked" }
				end
				if not DataService.SpendMoney(player, price) then
					return { ok = false, reason = "money" }
				end
				DataService.GrantSpear(player, sp.Id)
				data.EquippedSpearId = sp.Id
				if data.TutorialStep == 6 then
					data.TutorialStep = 7
					player:SetAttribute("TutorialStep", 7)
				end
				DataService.SyncAttributes(player)
				return { ok = true, spearId = sp.Id, equipped = sp.Id }
			elseif action == "Equip" then
				if type(arg) ~= "string" or not data.OwnedSpears[arg] then
					return { ok = false, reason = "not_owned" }
				end
				data.EquippedSpearId = arg
				DataService.SyncAttributes(player)
				return { ok = true, spearId = arg, equipped = arg }
			elseif action == "BuyBest" then
				return buyBestSpear(player)
			elseif action == "Seen" then
				if sp and data.OwnedSpears[arg] then
					data.PurchasedSpearsSeen[arg] = true
				end
				return { ok = true }
			end
			return { ok = false, reason = "unknown" }
		end
	end

	local redeemCode = Remotes:FindFirstChild("RedeemCode")
	if redeemCode and redeemCode:IsA("RemoteFunction") then
		redeemCode.OnServerInvoke = function(player, rawCode)
			if not DataService.Allow(player, "redeemCode", 1, 4) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data or type(rawCode) ~= "string" or #rawCode > 80 then
				return { ok = false, msg = "Invalid code" }
			end
			local code = rawCode:upper():gsub("^%s+", ""):gsub("%s+$", "")
			if code == "" then
				return { ok = false, msg = "Enter a code" }
			end
			local reward = Codes[code]
			if not reward then
				return { ok = false, code = "Invalid", msg = "Code not found" }
			end
			local used = data.UpdateLogCodes or "|"
			if used:find("|" .. code .. "|", 1, true) then
				return { ok = false, code = "Already", msg = "Already redeemed" }
			end
			-- Never consume a one-time code when the 24h timer would
			-- discard part of a boost. No partial grant of the other items.
			for _, item in ipairs(reward) do
				if item.Kind == "Boost" and (tonumber(data.Boosts[item.Boost]) or 0) + item.Seconds > 86400 then
					return { ok = false, code = "Full", msg = item.Boost .. " timer is full. Your code is still valid." }
				end
			end
			data.UpdateLogCodes = used .. code .. "|"
			grantItems(player, reward)
			return { ok = true, items = reward, msg = "Code redeemed!" }
		end
	end

	local indexClaim = Remotes:FindFirstChild("IndexClaim")
	if indexClaim and indexClaim:IsA("RemoteFunction") then
		indexClaim.OnServerInvoke = function(player, kind, id)
			if not DataService.Allow(player, "indexClaim", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			if kind == "Pet" then
				if type(id) ~= "string" or not data.DiscoveredPets[id] then
					return { ok = false, reason = "locked" }
				end
				if data.IndexPetClaims[id] then
					return { ok = false, reason = "claimed" }
				end
				local cash = IndexConfig.DiscoveryCashFor(id)
				-- SECURITY: rescue and exclusive animals are outside biome rewards.
				if cash <= 0 then return { ok = false, reason = "invalid" } end
				data.IndexPetClaims[id] = true
				DataService.AddMoney(player, cash)
				DataService.SyncAttributes(player)
				return { ok = true, cash = cash }
			elseif kind == "World" then
				if type(id) ~= "string" or not IndexConfig.IsClaimableWorld(id) then
					return { ok = false, reason = "invalid" }
				end
				if data.IndexClaims[id] then
					return { ok = false, reason = "claimed" }
				end
				local worldPets = PetConfig.GetWorldPets(id)
				for _, wp in ipairs(worldPets) do
					if not data.DiscoveredPets[wp.Id] then
						return { ok = false, reason = "incomplete" }
					end
				end
				data.IndexClaims[id] = true
				local cash = IndexConfig.CashFor(id)
				if cash > 0 then DataService.AddMoney(player, cash) end
				DataService.SyncAttributes(player)
				return { ok = true, cash = cash }
			end
			return { ok = false, reason = "unknown" }
		end
	end

	local indexOdds = Remotes:FindFirstChild("IndexOdds")
	if indexOdds and indexOdds:IsA("RemoteFunction") then
		indexOdds.OnServerInvoke = function(player)
			if not DataService.Allow(player, "indexOdds", 6, 16) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local luck = DataService.ComputeLuck(player)
			return {
				ok = true,
				luck = luck,
				sizes = MutationConfig.SizeChances(luck),
				visuals = MutationConfig.VisualChances(luck),
			}
		end
	end

	local purchase = Remotes:FindFirstChild("Purchase")
	if purchase and purchase:IsA("RemoteFunction") then
		purchase.OnServerInvoke = function(player, action, arg, confirmed)
			if not DataService.Allow(player, "purchase", 6, 24) then return { ok = false, reason = "Slow down", why = "Try again shortly" } end
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			if action == "SantaAccess" then
				return { ok = santaAllowed(player, data) }
			elseif action == "OpenSanta" then
				return openSanta(player, data)
			elseif action == "Catalog" then
				local products = {}
				if ProductCatalog.PaidEnabled then
					for _, item in ipairs(ProductCatalog.Items) do
						if supported(item) and item.Id > 0 then table.insert(products, item) end
					end
				end
				return { ok = true, products = products }
			elseif action == "Unseen" then
				return { ok = true, items = {} }
			elseif action == "GiftPending" then
				return { ok = true, gifts = {} }
			elseif action == "Odds" then
				local luck = DataService.ComputeLuck(player)
				return { ok = true, luck = luck, sizes = MutationConfig.SizeChances(luck), visuals = MutationConfig.VisualChances(luck) }
			elseif action == "Ack" or action == "CompSeen" or action == "FixedSeen" or action == "LostSeen" then
				return { ok = true }
			elseif action == "Buy" then
				return requestPurchase(player, data, arg)
			elseif action == "SimConfirm" and DataService.IsStudio then
				local pending = simulations[player]
				if not pending or pending.token ~= arg or os.clock() > pending.expires then return { ok = false } end
				simulations[player] = nil
				if confirmed ~= true or not activeProfile(player, data) then return { ok = false } end
				local item = pending.item
				local amount = packAmount(data, item)
				if item.Pass then
					data.OwnedPasses[passFields[item.Key]] = true
					DataService.SyncAttributes(player)
				elseif amount then
					grantPack(player, item, amount)
				elseif not grantExtra(player, data, item) then
					return { ok = false }
				end
				present(player, pending.token, item, amount)
				return { ok = true }
			end
			return { ok = false }
		end
	end

	local creatureGift = Remotes:FindFirstChild("CreatureGift")
	if creatureGift and creatureGift:IsA("RemoteFunction") then
		creatureGift.OnServerInvoke = function()
			return { ok = false, reason = "none" }
		end
	end

	MarketplaceService.ProcessReceipt = function(receiptInfo)
		local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local data = DataService.Get(player)
		if not data then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local pid = receiptInfo.ProductId
		-- SECURITY: zero is the unlinked sentinel, including for retired spin items.
		if type(pid) ~= "number" or pid <= 0 then return Enum.ProductPurchaseDecision.NotProcessedYet end
		-- Idempotency: Roblox may deliver the same receipt twice (e.g.
		-- after a server crash). Never grant twice for one PurchaseId.
		local purchaseId = receiptInfo.PurchaseId
		data.ProcessedPurchases = data.ProcessedPurchases or {}
		local meta = DataService.Meta[player]
		if not meta or not meta.loadedOK or meta.poisoned or meta.closing
			or type(purchaseId) ~= "string" or purchaseId == "" then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		-- A local grant can still be waiting for its first successful save.
		meta.pendingReceipts = meta.pendingReceipts or {}
		local function confirm()
			if meta.pendingReceipts[purchaseId] then
				if not DataService.Save(player) then
					local pending = meta.pendingReceipts[purchaseId]
					if type(pending) == "table" and not pending.notified and purchaseResult and activeProfile(player, data) then
						pending.notified = true
						purchaseResult:FireClient(player, "PendingProduct", { Key = pending.item.Key })
					end
					return Enum.ProductPurchaseDecision.NotProcessedYet
				end
				local notice = meta.pendingReceipts[purchaseId]
				meta.pendingReceipts[purchaseId] = nil
				if type(notice) == "table" then present(player, purchaseId, notice.item, notice.amount) end
			end
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		if data.ProcessedPurchases[purchaseId] then return confirm() end
		local granted = false
		local item = ProductCatalog.ByProductId(pid)
		local amount = item and packAmount(data, item)
		if amount then
			-- Honor pending receipts even after prompts are switched off.
			local balance = if item.Kind == "Cash" then data.Money else data.Power
			if balance + amount > 1e300 then return Enum.ProductPurchaseDecision.NotProcessedYet end
			grantPack(player, item, amount)
			granted = true
		elseif item and fulfillable(item) then
			granted = grantExtra(player, data, item)
		elseif VoidSpearConfig.IsProduct(pid) then
			local bundle = VoidSpearConfig.BundleForProduct(pid)
			local cnt = bundle and bundle.Count or 1
			data.LuckCharges = (data.LuckCharges or 0) + cnt
			data.VoidPaid = (data.VoidPaid or 0) + 1
			DataService.SyncAttributes(player)
			granted = true
		else
			for _, prod in ipairs(LuckySpinConfig.Products or {}) do
				if prod.ProductId == pid then
					data.SpinTickets = (data.SpinTickets or 0) + (prod.Spins or 1)
					DataService.SyncAttributes(player)
					granted = true
					break
				end
			end
		end
		if not granted then
			if item and item.Kind == "TrainBubble" then
				data.TrainBubbleCredit = (data.TrainBubbleCredit or 0) + 1
				granted = true
			elseif item and item.Kind == "AutoTrain" then
				data.OwnedPasses = data.OwnedPasses or {}
				data.OwnedPasses["AutoTrain"] = true
				granted = true
			end
		end
		if not granted then
			-- The player PAID Robux but we have no handler. Returning
			-- PurchaseGranted here would silently lose the purchase;
			-- NotProcessedYet keeps it pending for redelivery.
			warn("[ShopService] No grant handler for ProductId", pid, "(player", player.Name .. ") - leaving purchase pending")
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		-- SECURITY: count only platform-confirmed amounts, in the same persisted
		-- receipt as the reward. A retry or simulated checkout never increments it.
		local spent = receiptInfo.CurrencySpent
		if type(spent) == "number" and spent > 0 and spent % 1 == 0 then
			data.TotalRobuxSpent = (data.TotalRobuxSpent or 0) + spent
		end
		data.ProcessedPurchases[purchaseId] = true
		meta.pendingReceipts[purchaseId] = if amount or fulfillable(item) then { item = item, amount = amount } else true
		return confirm()
	end
end

return ShopService
