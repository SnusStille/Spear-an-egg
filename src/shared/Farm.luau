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
	return 1 + 0.9 * math.sqrt(math.clamp(tonumber(xp) or 0, 0, Farm.MaxXP) / Farm.MaxXP)
end

function Farm.Need(i)
	return math.min(10, 3 + math.floor(i / 4))
end

for i, row in Farm.Crops do
	row.Feed = math.round(12 * (row.XP / 7800) ^ 0.025 + (i - 1) * 2)
	row.HP = 2 + math.floor(math.log10(row.Health / 225) / 12)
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

function Farm.Portion(index, xp, available, requested)
	local row = Farm.Crops[index]
	if not row or (requested ~= 1 and requested ~= 5 and requested ~= 10) then
		return 0, 0
	end
	local left = math.max(0, Farm.MaxXP - xp)
	local used = math.min(available, math.ceil(left / row.Feed), requested)
	return used, math.min(used * row.Feed, left)
end

function Farm.Feed(profile, uid, index, quantity, preview)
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
	local used, gain = Farm.Portion(index, xp, bag[key], if quantity == nil then 1 else quantity)
	if used == 0 then
		return nil, "Choose 1, 5 or 10."
	end
	-- Only charge the portion the player saw, even if a harvest just arrived.
	if preview ~= nil and preview ~= used then
		return nil, "Fruit count changed. Check the portion."
	end
	bag[key] -= used
	pet.GrowthXP = xp + gain
	return gain, nil, used
end

-- Per-player trees avoid last-hit stealing. Only the server calls this with
-- a registered tree, server time and a server-generated critical roll.
function Farm.Hit(profile, nodes, id, now, critical)
	local i = math.ceil(id / Farm.PerZone)
	local row, farm = Farm.Crops[i], profile.Farm
	if not row or i > farm.Zone then
		return nil, "Finish the previous grove first."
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
	local power = math.max(0, tonumber(profile.Power) or 0)
	local damage = math.min(node.hp, (1 + math.floor(math.log10(power + 1) / 14)) * (if critical then 2 else 1))
	node.hp -= damage
	local result = { ok = true, hp = node.hp, damage = damage, critical = critical, id = id, zone = i }
	if node.hp == 0 then
		node.ready = now + Farm.Regrow
		local key = tostring(i)
		result.amount = if id == Farm.SunTree(i, now) then math.min(2, space) else 1
		farm.Fruit[key] = (farm.Fruit[key] or 0) + result.amount
		result.ready = node.ready
		if farm.Zone == i and i < #Farm.Crops then
			farm.Progress += 1
			if farm.Progress >= Farm.Need(i) then
				farm.Zone += 1
				farm.Progress = 0
				result.unlocked = farm.Zone
			end
		end
	end
	return result
end
return Farm
