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
				Enum = r.Enum,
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
-- Load the exact service with a controlled clock, network and profile store.
local passed = 0
local function check(name, good)
	assert(good, name)
	print("PASS", name)
	passed += 1
end
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local v = r.Vector3
local forest = r.deserializeModel(fs.readFile("src/assets/VoidedForest.rbxm"))[1]
local entry = forest:FindFirstChild("VoidEntry", true)
local origin = entry.CFrame.Position
local people, profiles = {}, {}
local Data = {
	Meta = {},
	Get = function(p)
		return profiles[p]
	end,
	Allow = function()
		return true
	end,
}
local function user()
	local p = {
		active = true,
		Character = {},
		SetAttribute = function(self, k, v)
			self[k] = v
		end,
	}
	p.Character.root = { Position = origin }
	p.FindFirstChildOfClass = function()
		return nil
	end
	p.Character.FindFirstChild = function(self, key)
		if key == "Rift Pickaxe" then
			return self.held
		end
		return self.root
	end
	p.hum = {
		Health = 100,
		TakeDamage = function(self, n)
			self.Health -= n
		end,
	}
	p.Character.FindFirstChildOfClass = function()
		return p.hum
	end
	p.GetAttribute = function()
		return false
	end
	profiles[p] = {
		Pets = {},
		PlacedPets = {},
		VoidResearch = { Crystals = {}, Notes = {}, Eggs = 0, Wins = 0, Hunts = 0, LastDragon = 0, Pearls = 0 },
	}
	Data.Meta[p] = { loadedOK = true }
	table.insert(people, p)
	return p, profiles[p].VoidResearch
end
function Data.SpendMoney(p, price)
	assert(price == C.PickaxePrice and price > 0)
	if (profiles[p].Money or 0) < price then
		return false
	end
	profiles[p].Money -= price
	return true
end
function Data.AddMoney(p, value)
	profiles[p].Money += value
end
local a, ra = user()
local b, rb = user()
local c, rc = user()
local players = {
	PlayerRemoving = signal(),
	GetPlayers = function()
		return people
	end,
}
local rises = 0
local remote = {
	FireAllClients = function(_, kind, ends)
		assert(kind == "DragonRise" and ends % 1800 == 600)
		rises += 1
	end,
	OnServerEvent = signal(),
	SetAttribute = function(self, k, x)
		self[k] = x
	end,
	FireClient = function(self, p, k, x, y, z, extra)
		p[k] = x
		if k == "Shop" then
			p.pages = y
		elseif k == "Hatched" then
			p.reward = extra
		end
	end,
}
local prompts, clock = {}, 3600
local function make(class)
	if class == "RemoteEvent" then
		return remote
	end
	assert(class == "ProximityPrompt")
	local prompt = { Triggered = signal() }
	table.insert(prompts, prompt)
	return prompt
end
local ticket = 1
local random = {
	NextInteger = function(_, lo, hi)
		return math.clamp(ticket, lo, hi)
	end,
	NextNumber = function()
		return 0.5
	end,
}
local job
local task = {
	spawn = function(f)
		job = coroutine.create(f)
	end,
	wait = coroutine.yield,
}
local fake = {
	Shared = mock,
	WaitForChild = function(self)
		return self
	end,
	FindFirstChild = function()
		return nil
	end,
}
modules.DataService = Data
local service = L.load(fs.readFile("src/server/Modules/VoidRealmService.luau"), {
	debugName = "VoidRealmService",
	environment = {
		game = {
			GetService = function(_, k)
				return if k == "Players" then players else fake
			end,
		},
		workspace = {
			GetServerTimeNow = function()
				return clock
			end,
		},
		require = load,
		Vector3 = v,
		Vector2 = r.Vector2,
		Enum = r.Enum,
		CFrame = r.CFrame,
		script = { Parent = mock },
		task = task,
		Instance = { new = make },
		Random = {
			new = function()
				return random
			end,
		},
	},
})()
local crystals, pages = service.Landmarks(forest, origin)
check("twelve crystal targets", #crystals == 12 and crystals[1] ~= crystals[2] and crystals[2] ~= crystals[3])
check("six original journal texts", #pages == 6 and pages[6].text:find("Day ???", 1, true))
local crossing = {
	IsVisiting = function(p)
		return p.active
	end,
}
service.Init(crossing)
-- Lune exposes CFrame rather than Studio's derived Position property.
for i, part in crystals do
	crystals[i] = { Position = part.CFrame.Position }
end
for i, page in pages do
	page.part = { Position = page.part.CFrame.Position }
end
service.Landmarks = function()
	return crystals, pages
end
local rock = forest:FindFirstChild("Crack", true).CFrame.Position
local pose = service.MerchantPose(origin)
local kit = r.deserializeModel(fs.readFile("src/assets/VoidRelics.rbxm"))[1]
local tunic = kit.Mira.Tunic.CFrame
local function placed(obj)
	return pose * r.CFrame.new(0, 2.6, 0) * tunic:ToObjectSpace(obj.CFrame)
end
check(
	"Stille upright on base",
	placed(kit.Mira.Face).Position.Y > origin.Y + 4.9
		and math.abs(placed(kit.Mira.PrimaryPart).Position.Y - origin.Y - 0.18) < 0.001
)
check("Stille faces spawn", pose.LookVector:Dot((origin + v.new(15, 0, 0) - pose.Position).Unit) > 0.99)
for _, o in forest:GetDescendants() do
	if o:IsA("BasePart") and o.CanCollide and o ~= forest.PrimaryPart then
		local rel = o.CFrame:PointToObjectSpace(pose.Position)
		local s = o.Size * 0.5
		assert(math.abs(rel.X) > s.X + 3 or math.abs(rel.Z) > s.Z + 3 or math.abs(rel.Y) > s.Y + 7, o.Name)
	end
end
local used = {}
for _, part in crystals do
	assert(not used[tostring(part.Position)])
	used[tostring(part.Position)] = true
end
service.PlaceMerchant = function(point)
	return { Position = point }
end
crossing.OnForestReady({
	Parent = true,
	FindFirstChild = function()
		return { Position = rock }
	end,
}, { Position = origin })
check("eighteen landmarks plus merchant", #prompts == 19)
local function touch(p, id, move)
	for _, obj in prompts do
		if obj.Name == "Void" .. id then
			if move then
				p.Character.root.Position = obj.Parent.Position
			end
			obj.Triggered.fire(p)
			return
		end
	end
	error("missing prompt " .. id)
end
local function send(p, action)
	remote.OnServerEvent.fire(p, action, p.Shop)
end
local function visitShop(p)
	p.Character.root.Position = origin
	prompts[19].Triggered.fire(p)
end
check("dragon at the original star", remote.Arena == rock and remote.HP == 13000 and remote.Ends == 4200)
check(
	"hour and half-hour only",
	service.NewFight(1800, 1).ends == 2400 and service.NewFight(2400, 1) == nil and service.NewFight(3599.99, 1) == nil
)
check("multiplayer scaling", service.NewFight(3600, 2).hp == 19500)
touch(a, "Crystal1", true)
check("need pickaxe", next(ra.Crystals) == nil)
send(a, "Pickaxe")
check("no remote pickup", not ra.Pickaxe)
visitShop(a)
send(a, "Pickaxe")
check("insufficient funds reject pickaxe", not ra.Pickaxe)
profiles[a].Money = C.PickaxePrice * 2
send(a, "Pickaxe")
check("tool failure refunded", not ra.Pickaxe and profiles[a].Money == C.PickaxePrice * 2)
local axe = {
	IsA = function(_, c)
		return c == "Tool"
	end,
	GetAttribute = function(_, k)
		return k == "StilleMiningTool"
	end,
}
service.RestoreTool = function()
	return axe
end
visitShop(a)
send(a, "Pickaxe")
visitShop(a)
send(a, "Pickaxe")
check("charge only once across offers", profiles[a].Money == C.PickaxePrice)
touch(a, "Crystal1", true)
check("ownership without equipped tool cannot mine", not next(ra.Crystals))
a.Character.held = axe
check("archive hides missing logs", #a.pages == 0)
check("talk to Stille", ra.Pickaxe and a.Progress.pickaxe)
a.active = false
touch(a, "Crystal1", true)
a.active = true
check("outside forest ignored", next(ra.Crystals) == nil)
Data.Meta[a].poisoned = true
touch(a, "Crystal1", true)
Data.Meta[a].poisoned = false
check("poisoned profile ignored", next(ra.Crystals) == nil)
touch(a, "Crystal1", true)
touch(a, "Crystal1", true)
touch(a, "Crystal2", false)
check("far and duplicate ignored", ra.Crystals["1"] and not ra.Crystals["2"])
check("cooldown personal", a.Progress.readyAt["1"] == clock + 60 and a.Progress.crystals == 1)
rb.Pickaxe = true
b.Character.held=axe
touch(b, "Crystal1", true)
check("another player can mine", b.Progress.crystals == 1)
rb.Crystals = { ["12"] = true, ["1"] = true }
touch(b, "Crystal5", true)
check("legacy progress retained", b.Progress.crystals == 3 and rb.Crystals["12"])
for i = 2, 12 do
	touch(a, "Crystal" .. i, true)
end
clock += 59
touch(a, "Crystal1", true)
check("recharge at 59s", a.Progress.crystals == 12)
clock += 1
for i = 1, 7 do
	touch(a, "Crystal" .. i, true)
end
visitShop(a)
send(a, "Hatch")
check("nineteen insufficient", ra.Hunts == 0 and ra.Eggs == 0 and a.Progress.crystals == 19)
touch(a, "Crystal8", true)
touch(a, "Crystal9", true)
check("twenty caps pouch", a.Progress.crystals == 20 and ra.Crystals["20"] and not ra.Crystals["21"])
send(a, "Hatch")
check("distance checked", ra.Hunts == 0)
visitShop(a)
function Data.AddPet()
	return nil
end
send(a, "Hatch")
check("failed grant keeps twenty", ra.Hunts == 0 and ra.Crystals["20"])
local total, last = 0, nil
function Data.AddPet(_, id, s, vis, opts)
	assert(C.Get(id).Limited and s == "Normal" and opts.Locked)
	total += 1
	last = vis
	return {}
end
ticket = 100
send(a, "FakePetId")
send(a, "Golden")
check("no forged or unpaid mutation", total == 0)
send(a, "Hatch")
send(a, "Hatch")
check("show hatch details", a.reward.price == 0 and a.reward.stored == false and a.reward.size == "Normal")
check("cooldown survives trading", a.Progress.readyAt["1"] > clock and a.Progress.crystals == 0)
check(
	"one hatch for twenty",
	total == 1 and ra.Hunts == 1 and not next(ra.Crystals) and a.Hatched == "The Crowned Rift"
)
for i = 1, 6 do
	touch(a, "Note" .. i, true)
	touch(a, "Note" .. i, true)
end
check("archive bonus once", ra.Eggs == 3 and ra.Rewarded)
a.Character.held,b.Character.held=nil,nil
send(a, "Strike")
check("distance gates spear", remote.HP == 13000)
local function near(p)
	p.Character.root.Position = rock + v.new(1, 3, 1)
end
near(a)
near(b)
near(c)
ticket = 5
send(a, "Strike")
send(a, "Strike")
check("attack cooldown", remote.HP == 12800)
for i = 1, 34 do
	clock += 1
	send(a, "Strike")
	send(b, "Strike")
end
check(
	"damage capped and shared",
	a.Result.damage + b.Result.damage == 13000 and a.Result.earned and b.Result.earned and not c.Result
)
check("two contributors paid, idle unpaid", remote.HP == 0 and ra.Pearls == 5 and rb.Pearls == 5 and rc.Pearls == 0)
check("rejoin same window never pays twice", not service.Pay(ra, { start = 3600 }, 5) and ra.Pearls == 5)
send(a, "Summon")
send(a, "Strike")
check("no manual summon", remote.HP == 0 and ra.Wins == 1)
visitShop(a)
check("read recovered notes at Stille", #a.pages == 6 and a.pages[1].day == "1" and a.pages[6].day == "???")
local oldOffer = a.Shop
visitShop(a)
remote.OnServerEvent.fire(a, "Hatch", oldOffer)
check("expired shop packet ignored", ra.Eggs == 3)
send(a, "Void")
check("cost checked on server", ra.Eggs == 3 and ra.Pearls == 5)
send(a, "Golden")
send(a, "Golden")
check("retired infusions cannot be purchased", ra.Pearls == 5 and ra.Eggs == 3)
send(a, "Hatch")
send(a, "Hatch")
check("no second debit from open offer", ra.Eggs == 2)
for i = 1, 10 do
	ticket = i
	local rec = { Pearls = 3, Wins = 0, LastDragon = 0 }
	check("pearl payout " .. i, service.Pay(rec, { start = 3600 }, 1) == i and rec.Pearls == 3 + i)
end
local owned = { PetId = "PrismNautilus", Visual = "Normal", Size = "Huge", Income = 5 }
profiles[a].Pets.owned = owned
profiles[a].Pets.other = { PetId = "Meadow_1", Visual = "Normal" }
Data.RecordMutation = function(player, pet)
	assert(player == a and pet.Visual == "Void")
end
Data.CreatePetInstance = function(player, key, pet)
	assert(player == a and key == "owned" and owned == pet)
end
visitShop(a)
local function infuse(id)
	remote.OnServerEvent.fire(a, "Void", a.Shop, id)
end
ra.Pearls = 15
infuse("bad")
infuse("other")
profiles[a].PlacedPets.owned = {}
infuse("owned")
check("deny unknown, ordinary and placed pet", ra.Pearls == 15 and owned.Visual == "Normal")
profiles[a].PlacedPets.owned = nil
infuse("owned")
infuse("owned")
check("legacy item upgrade rejected", ra.Eggs == 2 and ra.Pearls == 15 and owned.Visual == "Normal")
owned.Visual = "Void"
visitShop(a)
ra.Pearls = 30
infuse("owned")
check("protect previous finish", ra.Pearls == 30)
local earnedBefore = owned.Income
send(a, "BuyHeart")
send(a, "BuyHeart")
check("single heart debit per E ticket", ra.Starhearts == 1 and ra.Pearls == 18)
visitShop(a)
profiles[a].PlacedPets.owned = true
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
profiles[a].PlacedPets.owned = nil
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "unknown")
check("heart rejects placed or missing", ra.Starhearts == 1 and not owned.Starheart)
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
check(
	"Starheart stacks over Void",
	ra.Starhearts == 0 and owned.Starheart and owned.Visual == "Void" and owned.Income == earnedBefore * 1.5
)
ra.Starhearts = 1
visitShop(a)
remote.OnServerEvent.fire(a, "UseHeart", a.Shop, "owned")
check("one heart per pet", ra.Starhearts == 1 and owned.Income == earnedBefore * 1.5)

visitShop(a)
send(a, "Close")
send(a, "Hatch")
check("closed shop denies exchange", ra.Eggs == 2)
local round = service.NewFight(3600, 1)
check("critical window", service.Strike(round, b, 3606) == 400)
check("jump evades pulse", not service.Pulse(round, b, 3607, 6))
check("stun gates next hit", service.Pulse(round, b, 3607, 3) and not service.Strike(round, b, 3608))
check("timeout no late damage", service.Strike(round, b, 4200) == nil)
assert(coroutine.resume(job))
clock = 5399
assert(coroutine.resume(job))
check("no early spawn", remote.HP == 0)
clock = 5400
assert(coroutine.resume(job))
check("automatic next spawn", remote.HP == 19500 and remote.Ends == 6000)
send(b, "Strike")
clock = 5407
c.Character.root.Position = rock + v.new(1, 7, 1)
assert(coroutine.resume(job))
check(
	"pulse damages grounded player but not jumper",
	b.hum.Health == 76 and c.hum.Health == 100 and remote.Attack == "Meteor"
)
clock = 5411
assert(coroutine.resume(job))
check("meteor warns both players", b.Mark and c.Mark)
c.Character.root.Position += v.new(15, 0, 0)
clock = 5413
assert(coroutine.resume(job))
check("meteor hits stationary player only", b.hum.Health == 45 and c.hum.Health == 100)
clock = 6000
assert(coroutine.resume(job))
check("timeout recap", b.Result.won == false and b.Result.damage == 200 and not b.Result.earned)
check("timeout no pearls", remote.HP == 0 and rb.Pearls == 5)
local dist = {}
for i = 1, 100 do
	ticket = i
	local _, id = service.Hatch(a, { Eggs = 1, Pearls = 0 }, random, "Hatch")
	dist[id] = (dist[id] or 0) + 1
end
check("species 65/30/5", dist.Duskmaw == 65 and dist.PrismNautilus == 30 and dist.CrownedRift == 5)
check("one alert per spawn", rises == 2)
local grants = 0
local stored = Data.AddPet
Data.AddPet = function()
	return nil
end
ra.Wins = 30
check("dragon failure retryable", not service.DragonReward(a, ra) and not ra.DragonAwarded)
local seen = {}
Data.AddPet = function(player, id, size, visual, opts)
	assert(player == a and C.Get(id) and opts.Locked and opts.Fresh and not seen[id])
	seen[id] = true
	grants += 1
	return { PetId = id }
end
local income = 0
for i, spec in C.BossPets do
	ra.Wins = spec.Goal - 1
	check("locked until win " .. spec.Goal, not service.DragonReward(a, ra) and grants == i - 1)
	service.Pay(ra, { start = 7200 + 1800 * i }, 1)
	send(a, "Sync")
	send(a, "Sync")
	local value = C.GetMoneyPerSecond(spec)
	check("stronger permanent prize " .. spec.Id, grants == i and seen[spec.Id] and value > income)
	income = value
end
check("win 30 awards locked dragon once", a.Progress.dragon and a.Progress.wins == 30 and grants == 5)
ra.DragonAwarded = nil
ra.DragonMilestones.VoidDragon = nil
profiles[a].DiscoveredPets = { VoidDragon = true }
send(a, "Sync")
check("prior discovery prevents extra grant", ra.DragonAwarded and grants == 5)
check("eight limited, three hatchable", #C.VoidCollection == 8 and #C.ForestPets == 3 and C.Get("VoidDragon").Limited)
local seenRigs = {}
for _, spec in C.VoidCollection do
	assert(not seenRigs[spec.SourceId or spec.Id])
	seenRigs[spec.SourceId or spec.Id] = true
	check("distinct limited rig " .. spec.Id, spec.Id == "VoidDragon" or spec.SourceId:match("^Rift_[1-7]$") ~= nil)
end
local income = 0
for i, pet in C.ForestPets do
	local amount = C.GetMoneyPerSecond(pet)
	check("ascending egg income " .. i, amount > income and amount < C.BossPets[1].Income)
	income = amount
end
local amounts = { "$2Dc", "$5Dc", "$16Dc", "$40Dc", "$70Dc", "$104Dc", "$150Dc", "$200Dc" }
local formatMoney = load("NumberFormat").Money
check("pickaxe price", formatMoney(C.PickaxePrice) == "$3UDc")
for i, spec in C.VoidCollection do
	check("base income " .. spec.DisplayName, formatMoney(C.GetMoneyPerSecond(spec)) == amounts[i])
end
print("TOTAL", passed)
