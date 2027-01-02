-- Fruit order, XP, tree health and grove names from the supplied EggGame.Config/Trees.
-- Compress their exponential egg economy into a curve for individual pets.
local Farm = {}
Farm.Crops = {
	{ Name = "Apple Orchard", Fruit = "Apple", XP = 7800, Health = 225 },
	{ Name = "Banana Beach", Fruit = "Banana", XP = 180000, Health = 450 },
	{ Name = "Strawberry Garden", Fruit = "Strawberry", XP = 950000, Health = 940000 },
	{ Name = "Grape Vineyard", Fruit = "Grapes", XP = 2400000, Health = 3700000 },
	{ Name = "Bramble Woods", Fruit = "Blackberry", XP = 6700000, Health = 1.6E+07 },
	{ Name = "Zen Garden", Fruit = "Pear", XP = 1.8E+07, Health = 65500000 },
	{ Name = "Mango Jungle", Fruit = "Mango", XP = 4.2E+07, Health = 2.3E+08 },
	{ Name = "Pepper Canyon", Fruit = "Pepper", XP = 1.7E+08, Health = 1.69E+09 },
	{ Name = "Pineapple Island", Fruit = "Pineapple", XP = 2.1E+09, Health = 6.55E+10 },
	{ Name = "Watermelon Farm", Fruit = "Watermelon", XP = 4.9E+09, Health = 2.3E+11 },
	{ Name = "Dragon Volcano", Fruit = "Dragonfruit", XP = 1E+10, Health = 6.55E+11 },
	{ Name = "Golden Temple", Fruit = "Golden Apple", XP = 2E+10, Health = 1.8E+12 },
	{ Name = "Sky Kingdom", Fruit = "Golden Pepper", XP = 2.1E+12, Health = 3.7E+13 },
	{ Name = "Starfall Orchard", Fruit = "Starfruit", XP = 2E+13, Health = 1E+16 },
	{ Name = "Celestial Palace", Fruit = "Durian", XP = 4E+15, Health = 1E+17 },
	{ Name = "Crystal Roots", Fruit = "Crystal Pomegranate", XP = 1E+17, Health = 1.4E+19 },
	{ Name = "Spirit Forest", Fruit = "Spirit Plum", XP = 2E+18, Health = 2.35E+21 },
	{ Name = "Thunder Peaks", Fruit = "Storm Cherry", XP = 8E+19, Health = 3.5E+24 },
	{ Name = "Abyssal Reef", Fruit = "Coral Kiwi", XP = 3.2E+21, Health = 5.3E+27 },
	{ Name = "Ember Wastes", Fruit = "Ember Fig", XP = 1.28E+23, Health = 8E+30 },
	{ Name = "Frozen Throne", Fruit = "Frost Peach", XP = 5.1E+24, Health = 1.2E+34 },
	{ Name = "Cosmic Gate", Fruit = "Star Coconut", XP = 2.05E+26, Health = 1.8E+37 },
	{ Name = "Steam Factory", Fruit = "Brass Acorn", XP = 8.2E+27, Health = 2.7E+40 },
	{ Name = "Neon City", Fruit = "Neon Avocado", XP = 3.28E+29, Health = 4.05E+43 },
	{ Name = "Mecha Fortress", Fruit = "Iron Pinecone", XP = 1.312E+31, Health = 6.075E+46 },
	{ Name = "Cyber Lab", Fruit = "Plasma Lemon", XP = 5.248E+32, Health = 2.11E+51 },
	{ Name = "Orbital Station", Fruit = "Zero-G Melon", XP = 2.0992E+34, Health = 8.21E+56 },
	{ Name = "Quantum Core", Fruit = "Quantum Berry", XP = 8.3968E+35, Health = 1.97E+62 },
	{ Name = "Galaxy Graveyard", Fruit = "Gravity Papaya", XP = 3.36E+37, Health = 4.53E+67 },
}
Farm.MaxXP = 8000
Farm.Capacity = 200
Farm.Reach = 68
Farm.Cooldown = 0.62
Farm.Regrow = 28
Farm.PerZone = 5
Farm.Start = 1345
Farm.End = 2979
Farm.Axis = 800
Farm.Y = 8

-- Spear training milestones. Early groves fit the first machines, later
-- ones follow the biome gates up to the final stretch of Shattered Reality.
local gates = {
	0,
	12,
	48,
	90,
	160,
	320,
	630,
	2400,
	9000,
	180000,
	4e6,
	2e8,
	9.5e9,
	1e11,
	1.1e12,
	4.5e12,
	1.8e13,
	2e14,
	2.4e15,
	3.5e16,
	5e17,
	8.2e18,
	5e20,
	4e22,
	8e23,
	1.6e25,
	6.7e27,
	2e29,
	6.7e30,
}
Farm.BloomChance = 0.02
Farm.BloomGuarantee = 50
Farm.BloomMultiplier = 1.35
Farm.ChainTime = 4
function Farm.Unlocked(power)
	if type(power) ~= "number" or power ~= power or power == math.huge then
		return 1
	end
	for i = #gates, 2, -1 do
		if power >= gates[i] then
			return i
		end
	end
	return 1
end

function Farm.Stage(xp)
	if xp >= Farm.MaxXP then
		return "Legend"
	end
	if xp >= 4000 then
		return "Guardian"
	end
	if xp >= 1500 then
		return "Champion"
	end
	if xp >= 400 then
		return "Junior"
	end
	return "Baby"
end

-- A species has a stable preference even after rejoining or being gifted.
function Farm.Favorite(petId)
	local value = 0
	for i = 1, #petId do
		value = (value * 31 + string.byte(petId, i)) % #Farm.Crops
	end
	return value + 1
end

function Farm.Zone(x)
	return math.clamp(math.floor((x - 1411) / 56) + 2, 1, #Farm.Crops)
end

function Farm.Left(i)
	return if i == 1 then Farm.Start else 1411 + 56 * (i - 2)
end

function Farm.FruitPoint(center)
	return center + Vector3.new(-7, 4, if center.Z > Farm.Axis then -6 else 6)
end

function Farm.Scale(xp)
	return 1 + 0.9 * math.clamp(tonumber(xp) or 0, 0, Farm.MaxXP) / Farm.MaxXP
end

function Farm.Need(i)
	return math.min(10, 3 + math.floor(i / 4))
end

for i, row in Farm.Crops do
	row.Power = gates[i]
	row.Feed = math.round(12 + (i - 1) * 24 / (#Farm.Crops - 1))
	row.HP = 2 + math.floor(math.log10(row.Health / 225) / 12)
end

-- Free shell companions. Only the server can equip one or record a circuit.
Farm.Shells = {
	{ Name = "Peach Puff", Key = "Basic", Need = 1 },
	{ Name = "Ice Floe", Key = "Rare", Need = 2 },
	{ Name = "Berry Mist", Key = "SuperRare", Need = 4 },
	{ Name = "Sea Glass", Key = "Epic", Need = 7 },
	{ Name = "Solar Flare", Key = "Prismatic", Need = 10 },
	{ Name = "Lime Spark", Key = "Hyper", Need = 16 },
	{ Name = "Rift Crown", Key = "Demon", Need = 23 },
	{ Name = "Bone Dragon", Key = "BoneDragon", Need = 29 },
}
function Farm.Mastered(farm)
	local n = 0
	for i in Farm.Crops do
		if ((farm.Harvests or {})[tostring(i)] or 0) >= Farm.Need(i) then
			n += 1
		end
	end
	return n
end
function Farm.CanWear(farm, key)
	if key == "" then
		return true
	end
	for _, skin in Farm.Shells do
		if key == skin.Key then
			return Farm.Mastered(farm) >= skin.Need
		end
	end
	return false
end

-- Cosmetic badges derive from the existing personal best, including old saves.
function Farm.Medal(ms)
	if type(ms) ~= "number" or ms <= 0 then
		return nil
	end
	return if ms <= 6000 then "GOLD" elseif ms <= 10000 then "SILVER" else "BRONZE"
end

-- One validated hit on each of five different trees in the grove.
-- This is a stopwatch, not a deadline. An interrupted round costs nothing.
function Farm.Lap(race, id, t, farm)
	if not race or math.ceil(id / Farm.PerZone) ~= race.zone or race.seen[id] then
		return
	end
	race.seen[id] = true
	race.count += 1
	if race.count == Farm.PerZone then
		local ms = math.max(1, math.round((t - race.start) * 1000))
		local k = tostring(race.zone)
		local best = farm.Times[k]
		if not best or ms < best then
			farm.Times[k] = ms
		end
		return ms, farm.Times[k], not best or ms < best
	end
end

function Farm.Count(bag)
	local total = 0
	for _, n in pairs(bag) do
		total += n
	end
	return total
end

-- Each grove has one double-yield tree. Clients can predict its glow,
-- but the server evaluates the harvest with its own clock.
function Farm.SunTree(zone, time)
	local slot = (math.floor(time / 60) + 3 * (zone - 1) + 1) % Farm.PerZone
	return (zone - 1) * Farm.PerZone + slot + 1
end

-- The giant fruit and the double harvest never compete on the same tree.
function Farm.GiantTree(zone, time)
	if math.floor(time) % 180 >= 45 then
		return nil
	end
	local first = (zone - 1) * Farm.PerZone
	return first + 1 + (Farm.SunTree(zone, time) - first + 1) % Farm.PerZone
end

function Farm.Yield(index, petId, mastered)
	local bonus = (if mastered then 0.25 else 0) + (if petId and Farm.Favorite(petId) == index then 0.25 else 0)
	return math.round(Farm.Crops[index].Feed * (1 + bonus))
end

function Farm.Portion(index, xp, available, requested, giant, perFruit)
	local row = Farm.Crops[index]
	if not row or (requested ~= 1 and requested ~= 5 and requested ~= 10) then
		return 0, 0
	end
	local left = math.max(0, Farm.MaxXP - xp)
	local count = math.min(available, requested)
	local units = perFruit or row.Feed
	-- Serve giant portions first. Never spend the rest once full.
	local large = math.min(giant or 0, count, math.ceil(left / (2 * units)))
	local normal = math.min(count - large, math.ceil(math.max(0, left - 2 * large * units) / units))
	return large + normal, math.min(left, (large * 2 + normal) * units), large
end

function Farm.Feed(profile, uid, index, quantity, preview, shownXP)
	local pet = profile.Pets[uid]
	local crop = Farm.Crops[index]
	if not pet or not crop then
		return nil, "Select a pet and fruit."
	end
	local bag, key = profile.Farm.Fruit, tostring(index)
	if (bag[key] or 0) < 1 then
		return nil, "No fruit left."
	end
	local xp = pet.GrowthXP or 0
	if xp >= Farm.MaxXP then
		return nil, "Already fully grown."
	end
	local farm = profile.Farm
	local large = farm.Giant and farm.Giant[key] or 0
	local mastered = (farm.Harvests and farm.Harvests[key] or 0) >= Farm.Need(index)
	local used, gain, eaten = Farm.Portion(
		index,
		xp,
		bag[key],
		if quantity == nil then 1 else quantity,
		large,
		Farm.Yield(index, pet.PetId, mastered)
	)
	if used == 0 then
		return nil, "Choose 1, 5 or 10."
	end
	-- Only charge the portion the player saw, even if a harvest just arrived.
	if (preview ~= nil and preview ~= used) or (shownXP ~= nil and shownXP ~= gain) then
		return nil, "Fruit count changed. Check the portion."
	end
	if eaten > 0 then
		farm.Giant[key] -= eaten
	end
	bag[key] -= used
	pet.GrowthXP = xp + gain
	return gain, nil, used
end

-- A Sunbloom is consumed once and applies to exactly one server-owned UID.
-- The two independent enhancements can coexist without replacing the hatch roll.
function Farm.ApplyBloom(profile, uid)
	local pet = profile.Pets[uid]
	if not pet or pet.Sunbloom or (profile.Farm.Blooms or 0) < 1 then
		return nil
	end
	local income = pet.Income
	if type(income) ~= "number" or not (income > 0 and income < 1e299) then
		return nil
	end
	profile.Farm.Blooms -= 1
	pet.Sunbloom, pet.Locked, pet.Income = true, true, income * Farm.BloomMultiplier
	return pet
end

-- A five-fruit basket resets at midnight UTC. Each distinct variety
-- can leave one stamp, even if the player harvests it several times.
function Farm.Basket(farm, time)
	local day = math.floor(time / 86400)
	if not farm.Basket or day > farm.Basket.Day then
		farm.Basket = { Day = day, Mask = 0 }
	end
	local count = 0
	for i = 1, #Farm.Crops do
		if bit32.btest(farm.Basket.Mask, bit32.lshift(1, i - 1)) then
			count += 1
		end
	end
	return count
end

-- Per-player trees avoid last-hit stealing. Only the server calls this with
-- a registered tree, server time and a server-generated critical roll.
function Farm.Hit(profile, nodes, id, now, critical, bloomRoll)
	local i = math.ceil(id / Farm.PerZone)
	local row, farm = Farm.Crops[i], profile.Farm
	local level = Farm.Unlocked(profile.Power)
	if not row or i > level then
		return nil, "Train your spear to unlock this fruit."
	end
	local space = Farm.Capacity - Farm.Count(farm.Fruit)
	if space <= 0 then
		return nil, "Fruit bag full. Feed a pet!"
	end
	local node = nodes[id]
	if node and now < node.ready then
		return nil, "Regrowing"
	end
	if not node or node.hp <= 0 then
		node = { hp = row.HP, ready = 0 }
		nodes[id] = node
	end
	-- Every two extra unlocked groves add a point of damage on earlier trees.
	local damage = math.min(node.hp, (1 + math.floor((level - i) / 2)) * (if critical then 2 else 1))
	node.hp -= damage
	local result = { ok = true, hp = node.hp, damage = damage, critical = critical, id = id, zone = i }
	if node.hp == 0 then
		node.ready = now + Farm.Regrow
		local key = tostring(i)
		result.amount = if id == Farm.SunTree(i, now) then math.min(2, space) else 1
		farm.Fruit[key] = (farm.Fruit[key] or 0) + result.amount
		result.ready = node.ready
		farm.Giant = farm.Giant or {}
		farm.Harvests = farm.Harvests or {}
		if Farm.GiantTree(i, now) == id then
			farm.Giant[key] = (farm.Giant[key] or 0) + result.amount
			result.giant = true
		end
		local prior = farm.Harvests[key] or 0
		farm.Harvests[key] = math.min(prior + 1, 1e9)
		result.mastered = prior + 1 == Farm.Need(i)
		farm.Progress = math.min(farm.Harvests[tostring(level)] or 0, Farm.Need(level))
		local stamps = Farm.Basket(farm, now)
		local bit = bit32.lshift(1, i - 1)
		if stamps < 5 and not bit32.btest(farm.Basket.Mask, bit) then
			farm.Basket.Mask = bit32.bor(farm.Basket.Mask, bit)
			result.stamps = stamps + 1
			if result.stamps == 5 then
				farm.Blooms = (farm.Blooms or 0) + 1
				result.basket = true
			end
		end
		-- One roll per golden harvest, even for double yields.
		if id == Farm.SunTree(i, now) then
			farm.Dry = (farm.Dry or 0) + 1
			if (bloomRoll and bloomRoll < Farm.BloomChance) or farm.Dry >= Farm.BloomGuarantee then
				farm.Dry = 0
				farm.Blooms = (farm.Blooms or 0) + 1
				result.bloom = true
			end
		end
	end
	return result
end
return Farm
