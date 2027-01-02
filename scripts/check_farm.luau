-- Run from the repository root with lune run scripts/check_farm.luau
local fs, r, luau = require("@lune/fs"), require("@lune/roblox"), require("@lune/luau")
local Farm = luau.load(fs.readFile("src/shared/Farm.luau"))()
local Num = luau.load(fs.readFile("src/shared/NumberFormat.luau"))()
for i, shown in { [22] = "8.2Qi", [25] = "800Sx", [27] = "6.7Oc", [28] = "200Oc" } do
	assert(Num.Abbreviate(Farm.Crops[i].Power) == shown)
end
assert(Num.Abbreviate(8.199e18) == "8.19Qi")
local kit = r.deserializeModel(fs.readFile("src/assets/Orchard.rbxm"))[1]
assert(#Farm.Crops == 29 and #kit.Orchard:GetChildren() == 29 and #kit.FruitModels:GetChildren() == 29)
local ids = {}
for i, row in Farm.Crops do
	local grove = kit.Orchard["Grove" .. i]
	local start = Farm.Left(i)
	assert(Farm.Zone(start) == i and grove:GetAttribute("Zone") == i and grove.PrimaryPart.CanCollide)
	assert(kit.FruitModels[row.Fruit].PrimaryPart and row.Feed > 0)
	if i > 1 then
		assert(row.Feed >= Farm.Crops[i - 1].Feed and row.HP >= Farm.Crops[i - 1].HP)
	end
	for j = 1, 5 do
		local tree = grove["Tree" .. j]
		local id = tree:GetAttribute("TreeId")
		local p = tree.PrimaryPart.CFrame.Position
		assert(id == (i - 1) * 5 + j and not ids[id])
		assert(Farm.Zone(p.X) == i and math.abs(p.Z - Farm.Axis) > 6 and tree.Bark.CanCollide)
		assert((p - r.Vector3.new(start + 6, Farm.Y + 4, Farm.Axis)).Magnitude < Farm.Reach)
		ids[id] = true
	end
end
for _, v in kit:GetDescendants() do
	assert(not v:IsA("LuaSourceContainer"))
	if v:IsA("BasePart") then
		assert(v.Anchored and not v.CanTouch)
	end
end
assert(#ids == 145)
local function profile()
	return {
		Pets = { a = { PetId = "VoidDragon", Income = 12 }, b = { PetId = "VoidDragon", Income = 12 } },
		Farm = {
			Zone = 1,
			Fruit = {},
			Progress = 0,
		},
	}
end
local p = profile()
local nodes = {}
assert(not Farm.Hit(p, nodes, 6, 0, true) and not Farm.Hit(p, nodes, 0, 0, false))
assert(Farm.Hit(p, nodes, 1, 1, false).hp == 1 and Farm.Count(p.Farm.Fruit) == 0)
assert(Farm.Hit(p, nodes, 1, 2, false).ready == 30)
assert(not Farm.Hit(p, nodes, 1, 29.9, true) and Farm.Count(p.Farm.Fruit) == 1)
assert(Farm.Hit(profile(), {}, 1, 3, true).ready == 31)
assert(not Farm.Feed(p, "missing", 1) and not Farm.Feed(p, "a", 2))
assert(Farm.Feed(p, "b", 1) == 12 and not p.Pets.a.GrowthXP and p.Pets.b.GrowthXP == 12 and p.Pets.b.Income == 12)
assert(not Farm.Feed(p, "a", 1))
assert(Farm.Hit(p, nodes, 1, 30, true).hp == 0)
p.Pets.a.GrowthXP = Farm.MaxXP - 1
assert(Farm.Feed(p, "a", 1) == 1 and Farm.Scale(p.Pets.a.GrowthXP) == 1.9)
p.Farm.Fruit["1"] = Farm.Capacity
assert(not Farm.Feed(p, "a", 1) and not Farm.Hit(p, nodes, 3, 200, true) and Farm.Count(p.Farm.Fruit) == 200)
p = profile()
local time = 0
nodes = {}
for i, row in Farm.Crops do
	p.Power = row.Power
	assert(Farm.Unlocked(p.Power) == i)
	if i > 1 then
		local weak = profile()
		weak.Power = p.Power * 0.999
		weak.Farm.Zone = 29
		assert(Farm.Unlocked(weak.Power) == i - 1 and not Farm.Hit(weak, {}, i * 5, 0, true))
	end
	for n = 1, Farm.Need(i) do
		local id = (i - 1) * 5 + (n - 1) % 5 + 1
		time += Farm.Regrow
		local result
		for hit = 1, row.HP do
			time += 1
			result = assert(Farm.Hit(p, nodes, id, time, false))
		end
		assert(result.ready and result.mastered == (n == Farm.Need(i)))
		assert(Farm.Feed(p, "a", i) or Farm.Feed(p, "b", i) or p.Pets.b.GrowthXP == Farm.MaxXP)
	end
end
assert(Farm.Scale(0) == 1 and Farm.Scale(100) > Farm.Scale(50))
print("PASS 29 groves, 145 trees, 29 feeds, cooldowns, unlocks, cap, duplicate pets and no cross-player state")

-- One rotating bonus tree per grove. A second drop never advances two gates.
for zone in Farm.Crops do
	local rotations = {}
	for tick = 0, 4 do
		local id = Farm.SunTree(zone, tick * 60)
		assert(
			id == Farm.SunTree(zone, tick * 60 + 59.99) and math.ceil(id / Farm.PerZone) == zone and not rotations[id]
		)
		rotations[id] = true
	end
end
p = profile()
local bonus = Farm.SunTree(1, 159)
assert(Farm.Hit(p, {}, bonus, 159, true).amount == 2 and p.Farm.Fruit["1"] == 2 and p.Farm.Progress == 1)
p.Farm.Fruit["1"] = 199
assert(Farm.Hit(p, {}, bonus, 159, true).amount == 1 and p.Farm.Fruit["1"] == 200)
local before = p.Farm.Fruit["1"]
for _, invalid in { false, -1, 0, 1.5, 2, "10", 11, math.huge, 0 / 0, {} } do
	assert(not Farm.Feed(p, "a", 1, invalid))
end
assert(p.Farm.Fruit["1"] == before and not p.Pets.a.GrowthXP)
assert(Farm.Feed(p, "a", 1, 10) == 120 and p.Farm.Fruit["1"] == 190)
p.Pets.a.GrowthXP = 7984
local gain, _, used = Farm.Feed(p, "a", 1, 5)
assert(gain == 16 and used == 2 and p.Pets.a.GrowthXP == 8000 and p.Farm.Fruit["1"] == 188)
p.Farm.Fruit["1"] = 3
assert(Farm.Feed(p, "b", 1, 10) == 36 and p.Farm.Fruit["1"] == 0 and p.Pets.b.GrowthXP == 36)
print("PASS all 145 sun tree rotations, double yield, capacity edge, portions, invalid requests and XP conservation")

-- UTC boundary, with the same five fruit types on either side.
local fruit = profile()
fruit.Power = 1e32
local function take(zone, clock)
	return assert(Farm.Hit(fruit, {}, zone * 5, clock, false, 1))
end
for n = 1, 5 do
	local first = take(n, 86394 + n)
	assert(first.stamps == n and (first.basket == true) == (n == 5))
	assert(not take(n, 86394 + n).stamps)
end
assert(fruit.Farm.Blooms == 1 and not take(8, 86399).basket)
assert(take(1, 86400).stamps == 1 and fruit.Farm.Blooms == 1)
for n = 2, 5 do
	take(n, 86400)
end
assert(fruit.Farm.Blooms == 2)
print("PASS basket counts unique crops once per UTC day")

local gold = profile()
for k = 1, 50 do
	local result = assert(Farm.Hit(gold, {}, Farm.SunTree(1, k * 60), k * 60, true, 0.02))
	assert((result.bloom == true) == (k == 50))
end
assert(gold.Farm.Blooms == 1 and gold.Farm.Dry == 0)
assert(Farm.Hit(gold, {}, Farm.SunTree(1, 600), 600, true, 0.0199).bloom and gold.Farm.Blooms == 2)
assert(not Farm.ApplyBloom(gold, "other"))
local granted = Farm.ApplyBloom(gold, "b")
assert(granted.Income == 12 * 1.35 and granted.Locked and granted.Sunbloom)
assert(not Farm.ApplyBloom(gold, "b") and gold.Farm.Blooms == 1 and not gold.Pets.a.Sunbloom)
print("PASS low drop chance, dry protection, one consumable per UID, lock and income")

for i, row in Farm.Crops do
	local giant = Farm.GiantTree(i, 0)
	assert(giant ~= Farm.SunTree(i, 0) and math.ceil(giant / 5) == i)
	assert(Farm.GiantTree(i, 44.9) == giant and not Farm.GiantTree(i, 45) and Farm.GiantTree(i, 180))
	assert(Farm.Unlocked(row.Power) == i)
end
local big = profile()
local g = Farm.GiantTree(1, 1)
assert(Farm.Hit(big, {}, g, 1, true, 1).giant and big.Farm.Giant["1"] == 1)
big.Farm.Fruit["1"] = 5
assert(not Farm.Feed(big, "a", 1, 5, 5, 60))
assert(Farm.Feed(big, "a", 1, 5, 5, 72) == 72 and big.Farm.Giant["1"] == 0 and big.Farm.Fruit["1"] == 0)
local favorite = Farm.Favorite("VoidDragon")
assert(favorite >= 1 and favorite <= 29)
big.Farm.Harvests[tostring(favorite)] = Farm.Need(favorite)
big.Farm.Fruit[tostring(favorite)] = 10
big.Farm.Giant[tostring(favorite)] = 4
local amount = math.round(Farm.Crops[favorite].Feed * 1.5)
assert(Farm.Feed(big, "a", favorite, 1) == amount * 2)
big.Pets.a.GrowthXP = 7999
local final, _, usedFruit = Farm.Feed(big, "a", favorite, 10)
assert(
	final == 1
		and usedFruit == 1
		and big.Farm.Giant[tostring(favorite)] == 2
		and big.Farm.Fruit[tostring(favorite)] == 8
)
assert(Farm.Stage(8000) == "Legend" and Farm.Stage(0) == "Baby")
print("PASS 29 spear gates, giants, favorite, mastery, portions, no hidden spending at cap")

assert(math.abs(Farm.Scale(10 * Farm.Crops[29].Feed) - 1.0405) < 1e-6)
local album = { Times = {}, Harvests = {} }
assert(not Farm.CanWear(album, "Basic") and not Farm.CanWear(album, "Missing"))
local workshop = r.deserializeModel(fs.readFile("src/assets/Workshop.rbxm"))[1]
for i, row in Farm.Crops do
	local visible = 0
	local model = workshop:FindFirstChild(row.Fruit) or kit.FruitModels[row.Fruit]
	for _, p in model:GetDescendants() do
		if
			p:IsA("BasePart")
			and not p:IsA("MeshPart")
			and not p:FindFirstChildWhichIsA("SpecialMesh")
			and p.Transparency < 0.85
		then
			visible += 1
		end
	end
	assert(visible >= 3, row.Fruit)
	album.Harvests[tostring(i)] = Farm.Need(i)
	for _, skin in Farm.Shells do
		assert(workshop.Shells[skin.Key].PrimaryPart and Farm.CanWear(album, skin.Key) == (i >= skin.Need))
	end
end
assert(Farm.CanWear(album, "") and not Farm.CanWear(album, "Bogus"))
assert(not Farm.Medal(nil) and not Farm.Medal(0))
assert(Farm.Medal(6000) == "GOLD" and Farm.Medal(6001) == "SILVER")
assert(Farm.Medal(10000) == "SILVER" and Farm.Medal(10001) == "BRONZE")
for attempt, elapsed in { 12, 20, 6, 6 } do
	local race = { seen = {}, count = 0, start = 100, zone = 2 }
	for _, id in { 1, 6, 6, 9, 10, 7, 11 } do
		assert(Farm.Lap(race, id, 103, album) == nil)
	end
	assert(race.count == 4)
	local ms, best, record = Farm.Lap(race, 8, 100 + elapsed, album)
	assert(record == (attempt == 1 or attempt == 3))
	assert(ms == elapsed * 1000 and best == math.min(elapsed, 12) * 1000)
end
print("PASS 29 native fruit previews, 8 shell gates, 10 top fruit +0.0405x, circuit deduplication and best time")
