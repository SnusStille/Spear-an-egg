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
-- Real Santa SKU bindings. Market, policy, datastore and random are all local doubles.
local counts, expectedWeights = {}, {390, 240, 180, 120, 65, 5}
for i = 1, 1000 do
	local id = mods.ProductCatalog.SantaRoll(i).Id
	counts[id] = (counts[id] or 0) + 1
end
for i, spec in mods.ProductCatalog.SantaPets do
	check("exact odds " .. spec.Name, spec.Weight == expectedWeights[i] and counts[spec.Id] == expectedWeights[i])
end
check("outside odds domain", not mods.ProductCatalog.SantaRoll(0) and not mods.ProductCatalog.SantaRoll(1001))
local function santa(action, key, confirmed)
	now += 4
	return remote.Purchase.OnServerInvoke(plr, action, key, confirmed)
end
services.PolicyService = { GetPolicyInfoForPlayerAsync = function() error("offline") end }
check("policy unavailable blocks prompt", not santa("Buy", "SantaEgg1").ok)
now += 15
services.PolicyService.GetPolicyInfoForPlayerAsync = function() return {ArePaidRandomItemsRestricted = true} end
check("policy restriction blocks prompt", not santa("SantaAccess").ok and not santa("Buy", "SantaEgg1").ok)
now += 15
services.PolicyService.GetPolicyInfoForPlayerAsync = function() return {ArePaidRandomItemsRestricted = false} end
check("no free or client chosen outcome", not santa("OpenSanta", "Abyss_6").ok and not santa("Buy","SantaEgg100").ok)
local coins = profile.TotalRobuxSpent
for i, item in mods.ProductCatalog.SantaPacks do
	local key, id = item.Key, item.Id
	local cost, amount = ({80,200,640,2800})[i], ({1,3,10,50})[i]
	check("Santa link " .. key, id == santaIds[key] and id > 0 and item.Count == amount and cost == item.Robux)
	available[id], pricing[id] = false, cost
	table.insert(productPages[2], { ProductId = id })
	check("off sale " .. key, not santa("Buy",key).ok)
	available[id] = true -- offline mock only
	local prior = #profile.SantaEggs
	check("prompt alone grants nothing " .. key, santa("Buy",key).ok and market.promptedProduct == id and #profile.SantaEggs == prior)
	local order = "test_" .. key
	roll = if i == 4 then 1000 else 1
	-- First 49 ordinary, then one Big Golden result on the final egg.
	if i == 4 then
		sequence = table.create(98, 0.5)
		for _, x in { 0.01, 0.9, 0.97 } do table.insert(sequence, x) end
	end
	if i == 1 then
		P.failWrite = true
		check("failed write defers Santa", receipt(id,order,cost) == "pending" and not santa("OpenSanta").ok)
		P.failWrite = false
	end
	coins += cost
	check("one sealed pack " .. key, receipt(id,order,cost)=="granted" and receipt(id,order,cost)=="granted"
		and #profile.SantaEggs == prior + amount and #P.rows["101"].SantaEggs == prior + amount and profile.TotalRobuxSpent==coins)
end
players.PlayerRemoving.fire(plr)
now += 5
boot("Santa")
profile = D.Load(plr)
roll = 1
check("rejoin preserves all 64 eggs and sealed Divine", #profile.SantaEggs == 64 and profile.SantaEggs[64].Id == "SantaCrystalDragon" and profile.SantaEggs[64].S == "Big" and profile.SantaEggs[64].V == "Golden")
check("replayed pack after rejoin", receipt(santaIds.SantaEgg50,"test_SantaEgg50",2800)=="granted" and #profile.SantaEggs == 64)
services.PolicyService.GetPolicyInfoForPlayerAsync = function() return {ArePaidRandomItemsRestricted=true} end
check("restricted cannot open", not santa("OpenSanta").ok and #profile.SantaEggs==64)
now += 15
services.PolicyService.GetPolicyInfoForPlayerAsync = function() return {ArePaidRandomItemsRestricted=false} end
local add = D.AddPet
D.AddPet = function() return nil end
check("failed grant preserves egg", not santa("OpenSanta").ok and #profile.SantaEggs==64)
D.AddPet = add
local opened = santa("OpenSanta", "Frostpeak_1")
local openedUid = "pet_" .. issued
check("sealed roll beats client and later RNG", opened.ok and opened.id=="SantaCrystalDragon" and opened.remaining==63 and opened.size=="Big" and opened.visual=="Golden" and profile.Pets[openedUid].Locked)
profile.VoidResearch = {
	Crystals = { ["1"] = true, ["2"] = true, ["3"] = true },
	Notes = { ["1"] = true, ["???"] = true },
	Eggs = 2, Wins = 3, Hunts = 4, Pickaxe = true, Starhearts = 2, DragonMilestones = {Heart2=true}, LastDragon = 1800000000, Rewarded = false,
}
players.PlayerRemoving.fire(plr)
now += 5
boot("SantaOpen")
profile = D.Load(plr)
local research = profile.VoidResearch
check("rejoin preserves the hunt, pages and eggs", research.Pickaxe and research.Starhearts == 2 and research.DragonMilestones.Heart2 and research.Pearls == nil and research.LastDragon == 1800000000 and research.Crystals["3"] and research.Notes["???"]
	and research.Eggs == 2 and research.Wins == 3 and research.Hunts == 4 and not research.Rewarded)
check("opening persisted on leave", #profile.SantaEggs==63 and profile.Pets[openedUid].PetId=="SantaCrystalDragon" and profile.Pets[openedUid].Visual=="Golden" and profile.Pets[openedUid].Size=="Big")
table.insert(profile.SantaEggs,"Frostpeak_1")
local legacy=santa("OpenSanta")
check("TEST 13 sealed wolf converts by reward slot", legacy.ok and legacy.id=="SantaLobo" and legacy.size=="Normal" and legacy.visual=="Normal")
for index, old in {"Frostpeak_1","Frostpeak_2","Frostpeak_3","Frostpeak_4","Frostpeak_5","Abyss_6"} do
	local spec=mods.ProductCatalog.SantaPets[index]
	local configPet=mods.PetConfig.Get(spec.Id)
	check("Winter tier and model "..spec.Id,configPet.Tier==configPet.Rarity and configPet.Model==spec.Id and configPet.Name==spec.Name)
	for _, id in {old,spec.Id} do
		table.insert(profile.SantaEggs,{Id=id,S="Giant",V="Rainbow"})
		local result=santa("OpenSanta","Abyss_6")
		local delivered=profile.Pets["pet_"..issued]
		check("Santa exact grant "..id,result.id==spec.Id and result.id==delivered.PetId and result.income==mods.MutationConfig.Apply(configPet.Income,"Giant","Rainbow") and delivered.Visual=="Rainbow" and delivered.Locked and delivered.Size=="Giant" and #profile.SantaEggs==63)
	end
end
table.insert(profile.SantaEggs,"Meadow_2")
check("unknown reward retained for support",not santa("OpenSanta").ok and #profile.SantaEggs==64)
table.remove(profile.SantaEggs)
config.WinterReady=false
check("unavailable rig preserves egg",not santa("OpenSanta").ok and #profile.SantaEggs==63)
config.WinterReady=true
D.IsStudio=true
local token
function remote.PurchaseResult:FireClient(_, kind, info)
	if kind=="SimPrompt" then token=info.Token end
end
check("Studio cancel", santa("Buy","SantaEgg3").simulated and not santa("SimConfirm",token,false).ok and #profile.SantaEggs==63)
check("Studio confirm once", santa("Buy","SantaEgg3").simulated and santa("SimConfirm",token,true).ok
	and not santa("SimConfirm",token,true).ok and #profile.SantaEggs==66 and profile.TotalRobuxSpent==coins)
D.IsStudio=false
print("TOTAL_FAILED", fails)
assert(fails == 0, "see failed tests")
