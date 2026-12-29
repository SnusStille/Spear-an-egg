local r = require("@lune/roblox")
local fs = require("@lune/fs")
local L = require("@lune/luau")
local modules = {}
local mock = {
	WaitForChild = function(self, name)
		if name == "Shared" then
			return self
		else
			return name
		end
	end,
	GetAttribute = function()
		return nil
	end,
}
local function load(name)
	if not modules[name] then
		modules[name] = L.load(fs.readFile("src/shared/" .. name .. ".luau"), {
			debugName = name,
			environment = {
				Color3 = r.Color3,
				CFrame = r.CFrame,
				Vector3 = r.Vector3,
				Vector2 = r.Vector2,
				workspace = mock,
				script = { Parent = mock },
				game = {
					GetService = function()
						return mock
					end,
				},
				require = load,
			},
		})()
	end
	return modules[name]
end
local E, P, R, M, C =
	load("EconomyConfig"), load("PowerConfig"), load("RarityRatingConfig"), load("MutationConfig"), load("PetConfig")
-- Isolated simulation. Buy upgrades immediately and train without boosts,
-- with ten pets from slot 3 of the current world, replaced on each arrival.
local level, money, power, elapsed = 1, 0, 0, 0
for i, w in C.Worlds do
	local world = w.WorldId
	for _, luck in { 1, 2, 100, 15000 } do
		for _, chances in { R.Chances(world, luck), R.VoidChances(world, luck) } do
			local sum = 0
			for id, chance in pairs(chances) do
				assert(chance >= 0 and chance <= 1 and C.Get(id), world)
				sum += chance
			end
			assert(math.abs(sum - 1) < 1e-8, world)
		end
	end
	local nextWorld = C.Worlds[i + 1]
	if not nextWorld then
		break
	end
	local target = E.WorldUnlockPower(nextWorld.WorldId)
	assert(target > 0)
	local start = elapsed
	local income = C.GetMoneyPerSecond(w.Pets[3]) * 10
	while power < target do
		if level < E.Machine.MaxLevel and money >= E.MachineCost(level + 1) then
			level += 1
			money -= E.MachineCost(level)
		else
			local dt = E.Machine.ThrowInterval
			local hits = math.ceil((target - power) / P.PerHitAt(level))
			if level < E.Machine.MaxLevel then
				hits = math.min(hits, math.ceil((E.MachineCost(level + 1) - money) / (income * dt)))
			end
			elapsed += dt * hits
			power += P.PerHitAt(level) * hits
			money += income * dt * hits
		end
	end
	print(world, level, math.floor(elapsed - start), "s", math.floor(elapsed / 60), "min total")
end
for _, luck in { 1, 10, 100, 10000, math.huge } do
	local v, s = M.VisualChances(luck), M.SizeChances(luck)
	local function check(values)
		local sum = 0
		for _, p in pairs(values) do
			assert(p >= 0 and p <= 1)
			sum += p
		end
		assert(math.abs(sum - 1) < 1e-8)
	end
	check(v)
	check(s)
	print(
		("Luck %g, visual %.3f%%, 7 eggs %.3f%%, bigger %.3f%%"):format(
			luck,
			(1 - v.Normal) * 100,
			(1 - v.Normal ^ 7) * 100,
			(1 - s.Normal) * 100
		)
	)
end

assert(math.abs(M.VisualChances(1).Normal - 0.96) < 1e-10)
assert(math.abs(M.SizeChances(1).Normal - 0.93) < 1e-10)
math.randomseed(8008)
local rng = {
	NextNumber = function()
		return math.random()
	end,
}
local draws = 200000
local sizes, colors = {}, {}
for i = 1, draws do
	local size, color = M.Roll(rng, 1)
	sizes[size] = (sizes[size] or 0) + 1
	colors[color] = (colors[color] or 0) + 1
end
local function distribution(result, expected)
	for id, p in expected do
		local count = result[id] or 0
		assert(math.abs(count - draws * p) < 6 * math.sqrt(draws * p * (1 - p)) + 1, id)
	end
end
distribution(sizes, M.SizeChances(1))
distribution(colors, M.VisualChances(1))
print("Verified 200000 seeded size/colour rolls", colors)
modules.ShopBindings = { Products = {} }
local B = load("TrainingBubbleConfig")
local counts = { 0, 0, 0, 0 }
for i = 1, 100 do
	local tier = B.RollFree((i - 0.5) / 100)
	counts[tier.Mult] += 1
end
assert(counts[2] == 70 and counts[3] == 25 and counts[4] == 5)
local updates = load("UpdateLogConfig")
assert(#updates.Entries == 1 and updates.Entries[1].Title == "Update soon!")

-- Exercise the private server option builder without exposing a test API to the game.
local source, replacements = fs.readFile("src/server/Modules/ThrowService.luau")
	:gsub("return ThrowService%s*$", "return buildOption")
assert(replacements == 1)
local storage = {
	WaitForChild = function(self, name)
		return if name == "Shared" then mock else name
	end,
	GenerateGUID = function()
		return "offline"
	end,
}
local build = L.load(
	source,
	{
		environment = {
			game = {
				GetService = function()
					return storage
				end,
			},
			script = { Parent = mock },
			Random = {
				new = function()
					return rng
				end,
			},
			require = function(name)
				return modules[name] or (if name == "HatchConfig" then load(name) else {})
			end,
		},
	}
)()
local total = 0
for _, zone in load("ZoneConfig").Zones do
	for _, void in { false, true } do
		for _, luck in { 1, 2, 100, 15000 } do
			local world = if void then R.VoidWorld(zone.Id) else zone.Id
			local chances = if void then R.VoidChances(world, luck) else R.Chances(world, luck)
			for _ = 1, 7 do
				local opt = build({ DiscoveredPets = {} }, world, luck, C.GetWorldPets(world), chances)
				assert(opt.WorldId == world and chances[opt.PetId] > 0 and opt.OneIn == 1 / chances[opt.PetId])
				assert(not void or R.VoidEligible(C.Get(opt.PetId)))
				assert(opt.Rating >= 1 and opt.Rating < math.huge and opt.Mutation.Income > 0)
				total += 1
			end
		end
	end
end
print("Checked", total, "server options, normal and Void")
