local parent = script.Parent
local PetConfig = require(parent:WaitForChild("PetConfig"))
local EconomyConfig = require(parent:WaitForChild("EconomyConfig"))
require(parent:WaitForChild("NumberFormat"))

local RarityRatingConfig = {}
RarityRatingConfig.Label = "BASE ODDS"
RarityRatingConfig.BaseLabel = "BASE ODDS"

local Rarity = EconomyConfig.Rarity

local function goodLuck(value: number?): number?
	return if type(value) == "number" and value == value and value > 1 and value < math.huge then value else 1
end

function RarityRatingConfig.WorldLuckOf(key: string?)
	local v = key and Rarity.WorldLuck and Rarity.WorldLuck[key]
	return if type(v) == "number" and v == v and v >= 1 and v < math.huge then v else 1
end

local function worldExp(key: string)
	local v = Rarity.WorldLuckExponent and Rarity.WorldLuckExponent[key]
	if type(v) == "number" then return v end
	return math.clamp(((Rarity.Order[key] or 1) - 1) / math.max(1, Rarity.MaxOrder - 1), 0, 1)
end
RarityRatingConfig.WorldLuckExponent = worldExp

local function luckFactor(key: string, p: number)
	local v = Rarity.LuckExponent and Rarity.LuckExponent[key]
	if type(v) == "number" then return p ^ v end
	return EconomyConfig.LuckWeightMultiplier(p, Rarity.Order[key] or 1, Rarity.MaxOrder)
end

local function worldFactor(key: string, p: number)
	if p == 1 then return 1 end
	return p ^ worldExp(key)
end

local function tierWeight(key: string, value: number?, p: number)
	local entry = Rarity.BaseChance[key]
	if type(entry) ~= "number" or entry <= 0 then return 0 end

	return entry * luckFactor(key, goodLuck(value)) * worldFactor(key, p)
end

local function tierOf(p)
	return p.Tier or p.Rarity
end

local function exclusiveChance(key: string, value: number?, value2: number?)
	local v = Rarity.Exclusive and Rarity.Exclusive[key]
	if not v then return nil end
	local entry = Rarity.BaseChance[key]
	if type(entry) ~= "number" or entry <= 0 then return 0 end
	local goodLuck2 = goodLuck(value)
	local worldFactor2 = worldFactor(key, value2 or 1)
	local product = entry / 100 * worldFactor2
	local product2 = product * goodLuck2 ^ v.Exp
	local max = v.Max
	if product2 ~= product2 or product2 == math.huge or product >= max then return max end
	return max * product2 / (max + product2 - product)
end
RarityRatingConfig.ExclusiveChance = exclusiveChance

function RarityRatingConfig.Chances(p: string, value: number?, value2: number?)
	local worldPets = PetConfig.GetWorldPets(p)
	local worldLuck = RarityRatingConfig.WorldLuckOf(p)
	local v = 1
	if type(value2) == "number" and value2 == value2 and value2 > 0 and value2 < math.huge and value2 ~= worldLuck then
		v = value2 / worldLuck
	end
	local counts = {}
	for _, worldPet in ipairs(worldPets) do
		counts[tierOf(worldPet)] = (counts[tierOf(worldPet)] or 0) + 1
	end
	local sum, sum2 = 0, 0
	for k in pairs(counts) do
		local exclusiveChance2 = exclusiveChance(k, value, v)
		if exclusiveChance2 then
			sum += exclusiveChance2
		else
			sum2 += tierWeight(k, value, v)
		end
	end

	local remaining = math.max(0, 1 - sum)
	local result = {}
	for _, worldPet in ipairs(worldPets) do
		local tier = tierOf(worldPet)
		local exclusiveChance2 = exclusiveChance(tier, value, v)
		if exclusiveChance2 then
			result[worldPet.Id] = exclusiveChance2 / counts[tier]
		else
			result[worldPet.Id] = if sum2 > 0 then remaining * tierWeight(tier, value, v) / sum2 / counts[tier] else 0
		end
	end
	return result
end

function RarityRatingConfig.ChanceOf(p: string, p2: number?, value: number?)
	local result = PetConfig.Get(p)
	if not result then return 0 end
	return RarityRatingConfig.Chances(result.WorldId, p2, value)[result.Id] or 0
end

function RarityRatingConfig.ReferenceChance(p: string)
	return RarityRatingConfig.ChanceOf(p, 1, 1)
end

function RarityRatingConfig.TierChances(p: string, p2: number?)
	local result = {}
	for k, v in pairs(RarityRatingConfig.Chances(p, p2)) do
		local result2 = PetConfig.Get(k)
		if result2 then
			result[tierOf(result2)] = (result[tierOf(result2)] or 0) + v
		end
	end
	return result
end

function RarityRatingConfig.LabelChances(p: string, p2: number?)
	local result = {}
	for k, v in pairs(RarityRatingConfig.Chances(p, p2)) do
		local result2 = PetConfig.Get(k)
		if result2 then result[result2.Rarity] = (result[result2.Rarity] or 0) + v end
	end
	return result
end

local function oneIn(value: number): number?
	if type(value) ~= "number" or value ~= value or value <= 0 then return nil end
	return 1 / value
end

function RarityRatingConfig.For(p: string?, _: string?, _: string?)
	if not p then return nil end

	return oneIn(RarityRatingConfig.ReferenceChance(p))
end
RarityRatingConfig.ReferenceOneIn = RarityRatingConfig.For

local function ownRating(petId: string?)
	if type(petId) ~= "string" then return nil end
	local result = PetConfig.Get(petId)
	if not result then return nil end
	local key = tierOf(result)
	local v = Rarity.WorldLuck and result.WorldId and Rarity.WorldLuck[result.WorldId]
	if Rarity.Exclusive and Rarity.Exclusive[key] or type(v) ~= "number" then
		return RarityRatingConfig.For(petId)
	end
	local chance = RarityRatingConfig.ChanceOf(petId, 1)
	if type(chance) ~= "number" or chance ~= chance or chance <= 0 then
		return RarityRatingConfig.For(petId)
	end
	return RarityRatingConfig.WorldLuckOf(result.WorldId) / chance
end

local RealmRating = require(parent:WaitForChild("RealmRating"))
function RarityRatingConfig.RatingOf(petId: string?, p: number?)
	local ownRating2 = ownRating(petId)
	local v = if ownRating2 and type(petId) == "string" then PetConfig.Get(petId) else nil
	return if ownRating2 and v then ownRating2 * RealmRating.Of(v.WorldId, p) else ownRating2
end

function RarityRatingConfig.OneIn(p: string, luck: number?)
	return oneIn(RarityRatingConfig.ChanceOf(p, luck))
end

function RarityRatingConfig.ForHatch(data)
	if type(data) ~= "table" then return nil end
	local rating = RarityRatingConfig.RatingOf(data.PetId)
	if type(rating) == "number" and rating == rating and rating >= 1 and rating < math.huge then
		return rating
	end
	return RarityRatingConfig.ReferenceForHatch(data)
end
RarityRatingConfig.RatingForHatch = RarityRatingConfig.ForHatch

function RarityRatingConfig.ReferenceForHatch(node)
	if type(node) ~= "table" then return nil end
	if type(node.BaseOneIn) == "number" and node.BaseOneIn == node.BaseOneIn and node.BaseOneIn >= 1 then
		return node.BaseOneIn
	end
	if node.PetId and PetConfig.Get(node.PetId) then return RarityRatingConfig.For(node.PetId) end
	if type(node.Rating) == "number" then return node.Rating end
	return nil
end

function RarityRatingConfig.ActualForHatch(p)
	if type(p) ~= "table" then return nil end
	if p.Preview then return nil end
	if type(p.OneIn) == "number" and p.OneIn == p.OneIn and p.OneIn >= 1 then return p.OneIn end
	return nil
end

function RarityRatingConfig.CaptionFor(p): string
	RarityRatingConfig.ActualForHatch(p)

	return "RARITY RATING"
end

function RarityRatingConfig.Breakdown(p: string, value: number?)
	local result = PetConfig.Get(p)
	if not result then return nil end
	local tier = tierOf(result)
	local luck = goodLuck(value)
	local v = Rarity.Exclusive and Rarity.Exclusive[tier]
	local max = if v then v.Max else nil
	local actual = RarityRatingConfig.OneIn(p, luck)
	local count = 0
	for _, worldPet in ipairs(PetConfig.GetWorldPets(result.WorldId)) do
		if tierOf(worldPet) == tier then
			count += 1
		end
	end
	return {
		Tier = tier,
		Reference = RarityRatingConfig.For(p),
		WorldId = result.WorldId,
		WorldLuck = RarityRatingConfig.WorldLuckOf(result.WorldId),
		WorldExp = worldExp(tier),
		Luck = luck,
		LuckExp = if v then v.Exp else ((Rarity.Order[tier] or 1) - 1) / math.max(1, Rarity.MaxOrder - 1),
		Cap = max,
		CapOneIn = if max then 1 / max * math.max(1, count) else nil,
		Capped = max ~= nil and max <= (exclusiveChance(tier, luck, 1) or 0),
		Actual = actual,
	}
end

RarityRatingConfig.VoidMinLabels = { Legendary = true, Mythic = true, Secret = true, Divine = true, Cosmic = true }
function RarityRatingConfig.VoidEligible(worldPet): boolean
	return worldPet ~= nil and RarityRatingConfig.VoidMinLabels[worldPet.Rarity] == true
end

RarityRatingConfig.VoidFallbackWorld = "Forest"
function RarityRatingConfig.VoidWorld(world: string)
	for _, worldPet in ipairs(PetConfig.GetWorldPets(world)) do
		if RarityRatingConfig.VoidEligible(worldPet) then return world end
	end
	return RarityRatingConfig.VoidFallbackWorld
end
function RarityRatingConfig.VoidChances(p: string, p2: number?)
	p = RarityRatingConfig.VoidWorld(p)
	local result = RarityRatingConfig.Chances(p, p2)
	local sum, sum2 = 0, 0
	local worldPets = PetConfig.GetWorldPets(p)
	for _, worldPet in ipairs(worldPets) do
		if RarityRatingConfig.VoidEligible(worldPet) then
			local chance = result[worldPet.Id] or 0
			if Rarity.Exclusive and Rarity.Exclusive[tierOf(worldPet)] then
				sum += chance
			else
				sum2 += chance
			end
		end
	end
	local result2 = {}
	for _, worldPet in ipairs(worldPets) do
		local chance = result[worldPet.Id] or 0
		if not RarityRatingConfig.VoidEligible(worldPet) then
			result2[worldPet.Id] = 0
		elseif Rarity.Exclusive and Rarity.Exclusive[tierOf(worldPet)] then
			result2[worldPet.Id] = if sum2 > 0 then chance elseif sum > 0 then chance / sum else 0
		else
			result2[worldPet.Id] = if sum2 > 0 then chance / sum2 * math.max(0, 1 - sum) else 0
		end
	end
	return result2
end
return RarityRatingConfig