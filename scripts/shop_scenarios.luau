-- Runs in check_server.py --shop with local mock services and the release catalog.
local profile = D.Load(plr)
local buy = remote.Purchase.OnServerInvoke
local all = buy(plr, "Catalog").products
check("16 linked items, no legacy AutoTrain product", #all == 16 and mods.ShopBindings.Products.AutoTrain == 0)
local available, pricing = {}, {}
local productPages = { {}, {} }
for _, item in all do
	local snap = assert(catalogSnapshot[item.Key], item.Key)
	check("catalog " .. item.Key, item.Id == snap.id and item.Robux == snap.price)
	available[snap.id], pricing[snap.id] = snap.sale, snap.price
	if not item.Pass then
		local page = if #productPages[1] < 5 then 1 else 2
		table.insert(productPages[page], { ProductId = item.Id })
	end
end
function market:GetDeveloperProductsAsync()
	local page = 1
	return {
		IsFinished = false,
		GetCurrentPage = function()
			return productPages[page]
		end,
		AdvanceToNextPageAsync = function(self)
			page += 1
			self.IsFinished = true
		end,
	}
end
function market:GetProductInfoAsync(id)
	return { IsForSale = available[id], PriceInRobux = pricing[id], Creator = { CreatorTargetId = owner } }
end
local received, issued, payments, expectedSpend = {}, 0, {}, 0
services.HttpService.GenerateGUID = function()
	issued += 1
	return "pet_" .. issued
end
function remote.PurchaseResult:FireClient(_, kind)
	received[kind] = (received[kind] or 0) + 1
end
plr.Parent = players
local fields = { x2Cash = "2xMoney", x2Power = "2xPower", AutoTrain = "AutoTrain", AutoSkip = "AutoSkip" }
for _, item in all do
	local key, id = item.Key, item.Id
	now += 5
	if not available[id] then
		check("off sale blocks " .. key, not buy(plr, "Buy", key).ok)
		available[id] = true -- exercise the future on-sale state only in this mock
		now += 5
	end
	market.promptedProduct = nil
	local ok = buy(plr, "Buy", key).ok
	if item.Pass then
		check("pass prompt " .. key, ok and prompted[#prompted] == id)
		market.PromptGamePassPurchaseFinished.fire(plr, id, false)
		check("cancel " .. key, not profile.OwnedPasses[fields[key]])
		paid[id] = true
		market.PromptGamePassPurchaseFinished.fire(plr, id, true)
		now += 5
		check("owned and no repurchase " .. key, profile.OwnedPasses[fields[key]] and not buy(plr, "Buy", key).ok)
	else
		check("product prompt " .. key, ok and market.promptedProduct == id)
		local priorMoney, priorPower, priorBoost, priorPets = profile.Money, profile.Power, profile.Boosts.Power, issued
		local order = "test_" .. key
		if key == "Cash1" then
			local priorConfirmations = received.Granted
			P.failWrite = true
			check(
				"failed write and repeat defer receipt",
				receipt(id, order, item.Robux) == "pending" and receipt(id, order, item.Robux) == "pending"
			)
			check(
				"one pending notice before save",
				received.PendingProduct == 1 and received.Granted == priorConfirmations
			)
			P.failWrite = false
		end
		local r = receipt(id, order, item.Robux)
		local repeatResult = receipt(id, order, item.Robux)
		check(
			"receipt saved once " .. key,
			r == "granted" and repeatResult == "granted" and P.rows["101"].ProcessedPurchases[order]
		)
		payments[order] = id
		expectedSpend += item.Robux
		local exact = false
		if item.Kind == "Cash" then
			exact = profile.Money == priorMoney + math.max(priorMoney, 2500) * item.Pct
		elseif item.Kind == "Power" then
			exact = profile.Power == priorPower + math.floor(math.max(priorPower, 25) * item.Pct)
		elseif item.Kind == "Exclusive" then
			local pet = profile.Pets["pet_" .. issued]
			exact = issued == priorPets + 1 and pet.PetId == item.PetId and pet.Locked and pet.Bonus == item.Bonus
		elseif key == "TrainingPotion" then
			exact = profile.Boosts.Power == priorBoost + 900
		end
		check("exact reward " .. key, exact)
	end
end
check("16 confirmations and one pending", received.Granted == 16 and received.PendingProduct == 1)
local savedMoney, savedPower = profile.Money, profile.Power
players.PlayerRemoving.fire(plr)
boot("Next")
profile = D.Load(plr)
for key, field in fields do
	check("reload pass " .. key, profile.OwnedPasses[field])
end
for order, id in payments do
	assert(receipt(id, order) == "granted")
end
local petCount = 0
for _ in profile.Pets do
	petCount += 1
end
check(
	"replay after rejoin",
	profile.Money == savedMoney
		and profile.Power == savedPower
		and profile.TotalRobuxSpent == expectedSpend
		and petCount == 4
		and received.Granted == 16
)
-- Exercise the real Codes and Index handlers without a live economy.
local redeem = remote.RedeemCode.OnServerInvoke
local claim = remote.IndexClaim.OnServerInvoke
local tickets, luck = profile.SpinTickets, profile.Boosts.Luck
check("bad code is distinguishable from network failure", redeem(plr, "INVALID CODE").code == "Invalid")
profile.Boosts.Luck = 86400 - 599
check("code at boost cap preserves code and other rewards", redeem(plr, "SPEAR").code == "Full" and profile.SpinTickets == tickets and profile.Boosts.Luck == 86400 - 599)
profile.Boosts.Luck = luck
local redeemed = redeem(plr, "  spear  ")
check("SPEAR code grants 10 minutes of luck and one spin", redeemed.ok and profile.SpinTickets == tickets + 1 and profile.Boosts.Luck == luck + 600)
check("code replay refused", redeem(plr, "SPEAR").code == "Already" and profile.SpinTickets == tickets + 1)
check("no index cash for Rift pet", not claim(plr, "Pet", "Rift_6").ok and not profile.IndexPetClaims.Rift_6)
profile.DiscoveredPets.CinderKite = true
check("no index cash for rescue", not claim(plr, "Pet", "CinderKite").ok and not profile.IndexPetClaims.CinderKite)
mods.IndexConfig.DiscoveryCashFor = function(id) return if id == "Meadow_1" then 240 else 0 end
profile.DiscoveredPets.Meadow_1 = true
check("normal index claim", claim(plr, "Pet", "Meadow_1").ok and profile.Money == savedMoney + 240)
check("index claim once", not claim(plr, "Pet", "Meadow_1").ok and profile.Money == savedMoney + 240)
players.PlayerRemoving.fire(plr)
now += 5
boot("Codes")
profile = D.Load(plr)
check("code claim saved on rejoin", remote.RedeemCode.OnServerInvoke(plr, "Spear").code == "Already" and profile.SpinTickets == tickets + 1)
print("TOTAL_FAILED", fails)
assert(fails == 0, "see failed tests")
