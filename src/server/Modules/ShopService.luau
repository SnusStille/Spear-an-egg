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

local DataService = require(script.Parent:WaitForChild("DataService"))

local ShopService = {}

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
		if not data.OwnedSpears[sp.Id] and sp.Price and sp.Price <= data.Money and (not sp.Limited and not sp.Exclusive) then
			if not best or (sp.Luck or 1) > (best.Luck or 1) then
				best = sp
			end
		end
	end
	if not best then
		return { ok = false, reason = "money" }
	end
	DataService.SpendMoney(player, best.Price)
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
local passFields = { x2Cash = "2xMoney", x2Power = "2xPower" }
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

local function requestPass(player, data, key)
	local unavailable = { ok = false, reason = "Coming soon" }
	if not ProductCatalog.PaidEnabled or type(key) ~= "string" or not passFields[key] then return unavailable end
	local item = ProductCatalog.Get(key)
	if not item or not item.Pass or item.Id <= 0 or not activeProfile(player, data) then return unavailable end
	local now = os.clock()
	if attempts[player] and now - attempts[player] < 3 then return { ok = false, reason = "Slow down" } end
	attempts[player] = now
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(item.Id, Enum.InfoType.GamePass)
	end)
	if not ok or not info or not info.IsForSale or not info.Creator
		or (info.Creator.CreatorTargetId or info.Creator.Id) ~= game.CreatorId then return unavailable end
	local owned = verifyPass(player, data, item)
	if owned == true then return { ok = false, reason = "Already owned" } end
	if owned ~= false then return unavailable end
	local prompted = pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, player, item.Id)
	return if prompted then { ok = true, prompted = true } else unavailable
end

function ShopService.Init()
	if ProductCatalog.PaidEnabled then
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
			local item = ProductCatalog.ByPassId(id)
			if not purchased or not item or not passFields[item.Key] then return end
			local data = DataService.Get(player)
			if activeProfile(player, data) then verifyPass(player, data, item) end
		end)
	end
	local spearShop = Remotes:FindFirstChild("SpearShop")
	if spearShop and spearShop:IsA("RemoteFunction") then
		spearShop.OnServerInvoke = function(player, action, arg)
			local data = DataService.Get(player)
			if not data then return { ok = false, reason = "no_data" } end
			if action == "Buy" then
				local sp = SpearCatalog.Get(arg)
				if not sp then return { ok = false, reason = "missing" } end
				if data.OwnedSpears[sp.Id] then
					data.EquippedSpearId = sp.Id
					DataService.SyncAttributes(player)
					return { ok = true, spearId = sp.Id, equipped = sp.Id }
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
				if type(arg) == "string" then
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
			local data = DataService.Get(player)
			if not data or type(rawCode) ~= "string" then
				return { ok = false, msg = "Invalid code" }
			end
			local code = rawCode:upper():gsub("^%s+", ""):gsub("%s+$", "")
			if code == "" then
				return { ok = false, msg = "Enter a code" }
			end
			local reward = Codes[code]
			if not reward then
				return { ok = false, msg = "Code not found" }
			end
			local used = data.UpdateLogCodes or "|"
			if used:find("|" .. code .. "|", 1, true) then
				return { ok = false, code = "Already", msg = "Already redeemed" }
			end
			data.UpdateLogCodes = used .. code .. "|"
			grantItems(player, reward)
			return { ok = true, items = reward, msg = "Code redeemed!" }
		end
	end

	local indexClaim = Remotes:FindFirstChild("IndexClaim")
	if indexClaim and indexClaim:IsA("RemoteFunction") then
		indexClaim.OnServerInvoke = function(player, kind, id)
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
				data.IndexPetClaims[id] = true
				if cash > 0 then DataService.AddMoney(player, cash) end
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
	local purchaseResult = Remotes:FindFirstChild("PurchaseResult")
	if purchase and purchase:IsA("RemoteFunction") then
		purchase.OnServerInvoke = function(player, action, arg)
			local data = DataService.Get(player)
			if not data then return { ok = false } end
			if action == "Catalog" then
				local products = {}
				if ProductCatalog.PaidEnabled then
					for _, item in ipairs(ProductCatalog.Items) do
						if item.Pass and passFields[item.Key] and item.Id > 0 then table.insert(products, item) end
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
				if DataService.IsStudio then
					if type(arg) == "string" then
						if arg == "AutoTrain" then
							data.Settings.AutoTrainOn = true
							data.OwnedPasses["AutoTrain"] = true
						elseif arg == "AutoSkip" then
							data.Settings.AutoSkipOn = true
							data.OwnedPasses["AutoSkip"] = true
						elseif arg == "VIP" then
							data.OwnedPasses["VIP"] = true
						else
							data.OwnedPasses[passFields[arg] or arg] = true
						end
						DataService.SyncAttributes(player)
					end
					if purchaseResult and purchaseResult:IsA("RemoteEvent") then
						purchaseResult:FireClient(player, "ok", { key = arg })
					end
					return { ok = true, key = arg }
				end
				return requestPass(player, data, arg)
			elseif action == "SimConfirm" or action == "GiftAccept" then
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
					return Enum.ProductPurchaseDecision.NotProcessedYet
				end
				meta.pendingReceipts[purchaseId] = nil
			end
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		if data.ProcessedPurchases[purchaseId] then return confirm() end
		local granted = false
		if VoidSpearConfig.IsProduct(pid) then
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
			-- Catalog-driven grants for the remaining product kinds.
			-- NOTE: cash/power packs, rift eggs, machine levels, potions,
			-- offline-income double, starter pack and gifts have no grant
			-- handler yet — see docs/SECURITY.md. Do not put those
			-- products on sale until their handlers are implemented.
			local item = ProductCatalog.ByProductId(pid)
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
		data.ProcessedPurchases[purchaseId] = true
		meta.pendingReceipts[purchaseId] = true
		return confirm()
	end
end

return ShopService
