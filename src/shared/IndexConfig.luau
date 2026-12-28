local PetConfig = require(script.Parent:WaitForChild("PetConfig"))

local IndexConfig = {}

IndexConfig.LuckByOrder = { 0.03, 0.03, 0.04, 0.04, 0.04, 0.05, 0.05, 0.05, 0.05, 0.06, 0.06, 0.06, 0.06, 0.07, 0.07 }
IndexConfig.LuckPerWorld = IndexConfig.LuckByOrder[1]

function IndexConfig.LuckFor(item: string)
	local ZoneConfig = require(script.Parent:WaitForChild("ZoneConfig"))
	local result = ZoneConfig.Get(item)
	local luckByOrder = IndexConfig.LuckByOrder
	return luckByOrder[math.clamp(if result and result.Order then result.Order else 1, 1, #luckByOrder)]
end
IndexConfig.CashSeconds = 300

IndexConfig.DiscoverySeconds = 60
IndexConfig.DiscoveryRarityMult = { Common = 1, Rare = 1, Epic = 1, Legendary = 1, Mythic = 1 }

local currentIdSet
local function isWorldPet(key: string): boolean
	if not currentIdSet then
		local idSet = {}
		for _, world in ipairs(PetConfig.Worlds) do
			for _, pet in ipairs(world.Pets) do
				idSet[pet.Id] = true
			end
		end
		currentIdSet = idSet
	end
	return currentIdSet[key] == true
end

function IndexConfig.DiscoveryCashFor(p: string): number
	local result = PetConfig.Get(p)
	if not result or not PetConfig.IsReal(result) or not isWorldPet(p) then return 0 end
	local moneyPerSecond = PetConfig.GetMoneyPerSecond(result)
	if
		type(moneyPerSecond) ~= "number"
		or moneyPerSecond ~= moneyPerSecond
		or moneyPerSecond <= 0
		or moneyPerSecond == math.huge
	then
		return 0
	end
	local v = IndexConfig.DiscoveryRarityMult[result.Tier or result.Rarity] or 1
	return math.floor(moneyPerSecond * IndexConfig.DiscoverySeconds * v)
end

function IndexConfig.IsClaimableWorld(world: string)
	return PetConfig.WorldHasRealPets(world)
end

function IndexConfig.CashFor(p: string): number
	local sum = 0
	for _, worldPet in ipairs(PetConfig.GetWorldPets(p)) do
		sum += PetConfig.GetMoneyPerSecond(worldPet)
	end
	return math.floor(sum * IndexConfig.CashSeconds)
end

function IndexConfig.LuckMultiplier(list)
	if type(list) == "table" then
		local sum = 0
		for _, item in ipairs(list) do
			sum += IndexConfig.LuckFor(item)
		end
		return sum + 1
	end
	return 1 + IndexConfig.LuckPerWorld * math.max(0, tonumber(list) or 0)
end

return IndexConfig